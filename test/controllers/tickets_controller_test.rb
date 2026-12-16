# TicketsControllerTest
# Version 1.1 - 16/12/2026 - Lucas Andrade
#
# controller tests for the seven normal ticket actions (index, new, create, show, edit, update, destroy)
# these came from the rails scaffold, I added the comments so I know what each one checks
# nobody has picked a role so every test runs as a reviewer, who is allowed to do everything

require "test_helper"

class TicketsControllerTest < ActionDispatch::IntegrationTest
  # ticket one from the sample data, used by most of the tests
  setup do
    @ticket = tickets(:one)
  end

  # the list page loads
  test "should get index" do
    get tickets_url
    assert_response :success
  end

  # the empty form loads
  test "should get new" do
    get new_ticket_url
    assert_response :success
  end

  # sending the form saves one more ticket and goes to its page
  test "should create ticket" do
    assert_difference("Ticket.count") do
      post tickets_url, params: { ticket: { category: @ticket.category, department: @ticket.department, description: @ticket.description, severity: @ticket.severity, status: @ticket.status, ticket_type: @ticket.ticket_type, title: @ticket.title } }
    end

    assert_redirected_to ticket_url(Ticket.last)
  end

  # the detail page loads
  test "should show ticket" do
    get ticket_url(@ticket)
    assert_response :success
  end

  # the edit form loads
  test "should get edit" do
    get edit_ticket_url(@ticket)
    assert_response :success
  end

  # saving the edit form goes back to the ticket page
  test "should update ticket" do
    patch ticket_url(@ticket), params: { ticket: { category: @ticket.category, department: @ticket.department, description: @ticket.description, severity: @ticket.severity, status: @ticket.status, ticket_type: @ticket.ticket_type, title: @ticket.title } }
    assert_redirected_to ticket_url(@ticket)
  end

  # deleting removes one ticket and goes back to the list
  test "should destroy ticket" do
    assert_difference("Ticket.count", -1) do
      delete ticket_url(@ticket)
    end

    assert_redirected_to tickets_url
  end
end
