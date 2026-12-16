# TicketJsonTest
# Version 1.0 - 16/12/2026 - Lucas Andrade
#
# integration test for the JSON version of a ticket (the REST side of the app)
# the json should have the same details as the page, including the deadline from my gem
# ticket two in the sample data is In progress

require "test_helper"

class TicketJsonTest < ActionDispatch::IntegrationTest
  test "a ticket in json has who claimed it, who submitted it and the deadline" do
    ticket = tickets(:two)
    ticket.update!(assignee: "Lucas Andrade", submitted_by: "Aoife Murphy")

    get ticket_path(ticket, format: :json)
    assert_response :success

    json = JSON.parse(response.body)
    assert_equal "Lucas Andrade", json["assignee"]
    assert_equal "Aoife Murphy", json["submitted_by"]
    # these two come from the deadline_clock gem
    assert_not_nil json["due_at"]
    assert_equal ticket.deadline_status, json["deadline_status"]
  end
end
