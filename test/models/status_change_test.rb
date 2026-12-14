# StatusChangeTest
# Version 1.0 - 14/12/2026 - Lucas Andrade
#
# every time a ticket changes status there should be a line in its history

require "test_helper"

class StatusChangeTest < ActiveSupport::TestCase
  test "claiming a ticket writes a history line" do
    ticket = tickets(:one)

    assert_difference "StatusChange.count", 1 do
      ticket.claim
    end

    change = ticket.status_changes.last
    assert_equal "Open", change.from_status
    assert_equal "In progress", change.to_status
  end

  test "rejecting saves the reason in the history" do
    ticket = tickets(:two)
    ticket.reject("Already reported in another ticket")

    assert_equal "Already reported in another ticket", ticket.status_changes.last.reason
  end

  # ticket one is still Open, so it cant be resolved yet
  test "a move that isnt allowed writes nothing" do
    assert_no_difference "StatusChange.count" do
      tickets(:one).resolve
    end
  end
end
