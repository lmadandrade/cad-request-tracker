# TicketFlowTest
# Version 1.1 - 14/12/2026 - Lucas Andrade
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
    assert_select "td", "Screen is cracked"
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

    get ticket_path(ticket)
    assert_select "button", "Resolve"

    patch resolve_ticket_path(ticket)
    follow_redirect!

    assert_select ".alert-success", /updated/
    assert_select ".card-header span", "Resolved"
    assert_select "dd span", "Closed"
  end

  test "claim, ask for information and reply all show in the history" do
    ticket = tickets(:one)

    patch claim_ticket_path(ticket)
    patch ask_for_info_ticket_path(ticket)
    patch reply_ticket_path(ticket)
    follow_redirect!

    assert_select ".card-header span", "In progress"
    assert_select "#history li", 3
  end

  test "rejecting without a reason shows an error" do
    ticket = tickets(:two)

    patch reject_ticket_path(ticket), params: { reason: "" }
    follow_redirect!

    assert_select ".alert-danger"
    assert_select ".card-header span", "In progress"
  end

  # status only changes through the buttons now
  test "the edit page has no status dropdown" do
    get edit_ticket_path(tickets(:one))
    assert_select "select[name='ticket[status]']", false
  end

  # ticket one is Open and ticket two is In progress
  test "the list can be filtered by status" do
    get tickets_path(status: "Open")

    assert_select "td", tickets(:one).title
    assert_select "td", { text: tickets(:two).title, count: 0 }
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
end
