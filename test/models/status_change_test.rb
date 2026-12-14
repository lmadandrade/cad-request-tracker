# StatusChangeTest
# Version 1.1 - 14/12/2026 - Lucas Andrade
#
# changing status and the history line it leaves behind
# in the sample data ticket one is Open and ticket two is In progress

require "test_helper"

class StatusChangeTest < ActiveSupport::TestCase
  test "changing status writes a history line" do
    ticket = tickets(:one)

    assert_difference "StatusChange.count", 1 do
      assert ticket.change_status("In progress")
    end

    change = ticket.status_changes.last
    assert_equal "Open", change.from_status
    assert_equal "In progress", change.to_status
  end

  test "a rejected ticket can be moved to another status" do
    ticket = tickets(:one)
    ticket.update!(status: "Rejected")

    assert ticket.change_status("In progress")
  end

  test "rejecting without a reason is refused" do
    assert_no_difference "StatusChange.count" do
      assert_not tickets(:two).change_status("Rejected", reason: "")
    end
  end

  test "the rejection reason goes in the history and the conversation" do
    ticket = tickets(:two)
    assert ticket.change_status("Rejected", reason: "Needs manager approval")

    assert_equal "Needs manager approval", ticket.status_changes.last.reason
    assert_equal "Needs manager approval", ticket.messages.last.body
  end

  test "picking the same status does nothing" do
    assert_no_difference "StatusChange.count" do
      assert_not tickets(:one).change_status("Open")
    end
  end

  test "a status that doesnt exist is refused" do
    assert_not tickets(:one).change_status("Finished")
  end
end
