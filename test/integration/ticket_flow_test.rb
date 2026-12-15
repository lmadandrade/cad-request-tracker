# TicketFlowTest
# Version 1.2 - 14/12/2026 - Lucas Andrade
#
# integration tests, these go through the app like a user would
# going from page to page and checking what shows on screen

require "test_helper"

class TicketFlowTest < ActionDispatch::IntegrationTest
  test "raising a ticket and finding it on the list" do
    # start on the home page and go to the form
    get root_path
    assert_response :success
    assert_select "a", "New ticket"

    get new_ticket_path
    assert_response :success

    # fill in the form and send it, one new ticket should be saved
    assert_difference("Ticket.count", 1) do
      post tickets_path, params: { ticket: { title: "Screen is cracked", description: "My monitor has a crack across it", ticket_type: "request", department: "IT", category: "Hardware", severity: "Normal" } }
    end

    # saving sends you to the new tickets page, so follow it there
    follow_redirect!
    assert_select ".alert-success", /successfully created/
    assert_select "h1", "Screen is cracked"
    assert_select ".card-header span", "Open"
    # just raised so there is still plenty of time
    assert_select "dd span", "On track"

    # and it shows up on the list
    get tickets_path
    assert_select "td a", "Screen is cracked"
  end

  test "a ticket with no title shows an error and isnt saved" do
    assert_no_difference("Ticket.count") do
      post tickets_path, params: { ticket: { title: "", description: "No title on this one", ticket_type: "request", department: "IT", category: "Hardware", severity: "Low" } }
    end

    # stays on the form with the red error box
    assert_response :unprocessable_content
    assert_select ".alert-danger li", "Title can't be blank"
  end

  test "resolving a ticket closes its deadline" do
    ticket = tickets(:two)

    patch change_status_ticket_path(ticket), params: { status: "Resolved" }
    follow_redirect!

    assert_select ".alert-success", /updated/
    assert_select ".card-header span", "Resolved"
    assert_select "dd span", "Closed"
  end

  test "status changes show in the history" do
    ticket = tickets(:one)

    patch change_status_ticket_path(ticket), params: { status: "In progress" }
    patch change_status_ticket_path(ticket), params: { status: "Pending" }
    follow_redirect!

    assert_select ".card-header span", "Pending"
    assert_select "#history li", 2
  end

  test "rejecting without a reason shows an error" do
    ticket = tickets(:two)

    patch change_status_ticket_path(ticket), params: { status: "Rejected", reason: "" }
    follow_redirect!

    assert_select ".alert-danger"
    assert_select ".card-header span", "In progress"
  end

  # status is changed from the ticket page, not the edit form
  test "the edit page has no status dropdown" do
    get edit_ticket_path(tickets(:one))
    assert_select "select[name='ticket[status]']", false
  end

  # ticket one is Open and ticket two is In progress
  test "the list can be filtered by status" do
    get tickets_path(status: "Open")

    assert_select "td a", tickets(:one).title
    assert_select "td a", { text: tickets(:two).title, count: 0 }
  end

  test "sending a reply shows it in the conversation" do
    ticket = tickets(:two)

    post ticket_messages_path(ticket), params: { message: { author: "Reviewer", body: "Which folder do you need?" } }
    follow_redirect!

    assert_select "#conversation", /Which folder do you need/
    assert_select ".card-header span", "Pending"
  end

  test "an empty reply shows an error" do
    ticket = tickets(:two)

    assert_no_difference "Message.count" do
      post ticket_messages_path(ticket), params: { message: { author: "Reviewer", body: "" } }
    end
    follow_redirect!

    assert_select ".alert-danger"
  end

  test "an open ticket has a claim button and no status dropdown" do
    get ticket_path(tickets(:one))

    assert_select "button", "Claim"
    assert_select "select#status", false
  end

  test "a claimed ticket shows the status dropdown" do
    get ticket_path(tickets(:two))

    assert_select "select#status"
    assert_select "button", { text: "Claim", count: 0 }
  end

  test "an unclaimed ticket has no conversation box" do
    get ticket_path(tickets(:one))

    assert_select "#conversation", false
  end

  test "a reopened ticket shows the messages but no reply box" do
    ticket = tickets(:two)
    ticket.update!(status: "Resolved")
    ticket.messages.create!(author: "Requester", body: "It stopped working again")

    get ticket_path(ticket)

    assert_select "#conversation", /stopped working again/
    assert_select "#conversation textarea", false
  end

  test "claiming a ticket shows who has it" do
    patch claim_ticket_path(tickets(:one)), params: { name: "Lucas Andrade" }
    follow_redirect!

    assert_select ".avatar", "LA"
    assert_select "#owner", /Lucas Andrade/
  end

  test "reviewer messages show the name of who claimed, or Reviewer" do
    ticket = tickets(:two)
    ticket.messages.create!(author: "Reviewer", body: "Looking into it")

    get ticket_path(ticket)
    assert_select "#conversation strong", "Reviewer"

    ticket.update!(assignee: "Lucas Andrade")
    get ticket_path(ticket)
    assert_select "#conversation strong", "Lucas Andrade"
  end

  test "putting a ticket back to Open removes the claimer" do
    ticket = tickets(:two)
    ticket.update!(assignee: "Lucas Andrade")

    patch change_status_ticket_path(ticket), params: { status: "Open" }
    follow_redirect!

    assert_nil ticket.reload.assignee
    assert_select "#owner", false
    assert_select "button", "Claim"
  end
end
