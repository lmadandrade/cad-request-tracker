# RolesTest
# Version 1.0 - 15/12/2026 - Lucas Andrade
#
# integration tests for the reviewer and requester roles
# there are no real logins, the role menu keeps the role and name in the session

require "test_helper"

class RolesTest < ActionDispatch::IntegrationTest
  # picks a role in the menu like a user would
  def switch_to(role, name = nil)
    patch role_path, params: { role: role, name: name }
  end

  test "nobody has picked a role yet so they are a reviewer" do
    get tickets_path
    assert_select "a.nav-link", "All tickets"
    assert_select "#tickets tbody tr", Ticket.count
  end

  test "switching to requester saves the name" do
    switch_to "requester", "Lucas"
    follow_redirect!
    assert_select ".nav-link.dropdown-toggle", /Requester: Lucas/
    assert_select "a.nav-link", "My tickets"
  end

  test "a requester has to give a name" do
    switch_to "requester", ""
    assert_equal "Type your name to switch to requester.", flash[:alert]

    # still a reviewer, nothing was saved
    get tickets_path
    assert_select "a.nav-link", "All tickets"
  end

  test "a role that doesnt exist is refused" do
    switch_to "admin", "Lucas"
    assert_equal "That role doesnt exist.", flash[:alert]
  end

  test "a requester only sees their own tickets and no dashboard" do
    switch_to "requester", "Lucas"
    get tickets_path

    assert_select "#tickets td a", tickets(:one).title
    assert_select "#tickets td a", { text: tickets(:two).title, count: 0 }
    # the four boxes are only for reviewers
    assert_select ".row.g-3.mb-4", 0
  end

  test "a reviewer sees every ticket and the dashboard" do
    switch_to "reviewer"
    get tickets_path

    assert_select "#tickets td a", tickets(:one).title
    assert_select "#tickets td a", tickets(:two).title
    assert_select ".row.g-3.mb-4"
  end

  test "a requester cant open someone elses ticket" do
    switch_to "requester", "Lucas"
    get ticket_path(tickets(:two))
    assert_redirected_to tickets_path
    assert_equal "You can only see tickets you submitted.", flash[:alert]
  end

  test "a requester can open their own ticket but has no status or claim controls" do
    switch_to "requester", "Lucas"
    get ticket_path(tickets(:one))

    assert_response :success
    assert_select "a", "Edit"
    assert_select "select[name=status]", 0
    assert_select "button", { text: "Claim", count: 0 }
    assert_select "button", { text: "Delete", count: 0 }
  end

  test "a requester cant change the status, claim or delete" do
    switch_to "requester", "Lucas"
    ticket = tickets(:one)

    patch change_status_ticket_path(ticket), params: { status: "Resolved" }
    assert_redirected_to root_path
    patch claim_ticket_path(ticket), params: { name: "Lucas" }
    assert_redirected_to root_path
    assert_no_difference("Ticket.count") do
      delete ticket_path(ticket)
    end

    # nothing changed
    assert_equal "Open", ticket.reload.status
    assert_nil ticket.assignee
  end

  test "a requester can edit their own ticket but not the status" do
    switch_to "requester", "Lucas"
    ticket = tickets(:one)

    patch ticket_path(ticket), params: { ticket: { title: "Laptop screen is black", status: "Resolved" } }
    assert_redirected_to ticket_path(ticket)

    ticket.reload
    assert_equal "Laptop screen is black", ticket.title
    # status is not in the allowed params so it stays the same
    assert_equal "Open", ticket.status
  end

  test "a requester cant edit someone elses ticket" do
    switch_to "requester", "Lucas"
    patch ticket_path(tickets(:two)), params: { ticket: { title: "Hacked" } }
    assert_redirected_to tickets_path
    assert_not_equal "Hacked", tickets(:two).reload.title
  end

  test "a new ticket saves the name from the menu" do
    switch_to "requester", "Lucas"
    assert_difference("Ticket.count", 1) do
      post tickets_path, params: { ticket: { title: "Mouse not working", description: "Cursor jumps around", ticket_type: "request", department: "IT", category: "Hardware", severity: "Low" } }
    end

    assert_equal "Lucas", Ticket.order(:created_at).last.submitted_by
  end

  test "a reviewer can claim a ticket with the name from the menu" do
    switch_to "reviewer", "Lucas Andrade"
    ticket = tickets(:one)

    # the claim button sends the saved name in a hidden field
    get ticket_path(ticket)
    assert_select "input[type=hidden][name=name][value='Lucas Andrade']"

    patch claim_ticket_path(ticket), params: { name: "Lucas Andrade" }
    assert_equal "Lucas Andrade", ticket.reload.assignee
    assert_equal "In progress", ticket.status
  end

  test "a requester reply is saved as the requester" do
    switch_to "requester", "Aoife Murphy"
    ticket = tickets(:two)

    assert_difference("ticket.messages.count", 1) do
      post ticket_messages_path(ticket), params: { message: { body: "Any news?", author: "Reviewer" } }
    end

    # the author comes from the role, not from the form
    assert_equal "Requester", ticket.messages.last.author
  end

  test "a requester cant reply on someone elses ticket" do
    switch_to "requester", "Lucas"
    ticket = tickets(:two)

    assert_no_difference("ticket.messages.count") do
      post ticket_messages_path(ticket), params: { message: { body: "Hello" } }
    end
    assert_redirected_to tickets_path
  end
end
