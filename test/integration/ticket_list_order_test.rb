# TicketListOrderTest
# Version 1.0 - 16/12/2026 - Lucas Andrade
#
# the ticket list should show the newest ticket at the top
# in the sample data ticket one is made 2 days old and ticket two 1 day old

require "test_helper"

class TicketListOrderTest < ActionDispatch::IntegrationTest
  test "the list shows the newest ticket first" do
    tickets(:one).update_column(:created_at, 2.days.ago)
    tickets(:two).update_column(:created_at, 1.day.ago)

    get tickets_path

    assert_select "#tickets tbody tr:first-child td a", tickets(:two).title
    assert_select "#tickets tbody tr:last-child td a", tickets(:one).title
  end
end
