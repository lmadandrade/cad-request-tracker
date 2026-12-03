# TicketFlowTest
# Version 1.0 - 03/12/2026 - Lucas Andrade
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
    ticket = tickets(:one)

    get edit_ticket_path(ticket)
    assert_response :success

    patch ticket_path(ticket), params: { ticket: { status: "Resolved" } }
    follow_redirect!

    assert_select ".alert-success", /successfully updated/
    assert_select ".card-header span", "Resolved"
    assert_select "dd span", "Closed"
  end
end
