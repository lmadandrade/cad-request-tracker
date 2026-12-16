# HistoryReasonTest
# Version 1.0 - 16/12/2026 - Lucas Andrade
#
# the history box on the ticket page should show the reason when a ticket was rejected
# ticket two in the sample data is In progress

require "test_helper"

class HistoryReasonTest < ActionDispatch::IntegrationTest
  test "the history shows the reason a ticket was rejected" do
    patch change_status_ticket_path(tickets(:two)), params: { status: "Rejected", reason: "Needs manager approval" }
    follow_redirect!

    assert_select "#history li", /Needs manager approval/
  end
end
