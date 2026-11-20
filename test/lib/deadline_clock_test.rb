# DeadlineClockTest / Version 1.0 - 20/11/2026 - Lucas Andrade
# tests for my deadline_clock gem, written before the gem code
# working hours are mon to fri 9:00 to 17:00, so nights and weekends dont count
# dates used: mon 23/11/2026 to mon 30/11/2026
require "test_helper"

class DeadlineClockTest < ActiveSupport::TestCase
  # the example from my design, a Normal ticket gets 24 working hours
  # mon 10-17 is 7h, tue 8h, wed 8h, thu 9-10 is the last 1h
  test "24 working hours from monday 10:00 is due thursday 10:00" do
    assert_equal at(26, 10), DeadlineClock.due_at(at(23, 10), 24)
  end

  # Critical tickets get 4 hours, fits in the same day
  test "4 hours from monday 10:00 is due monday 14:00" do
    assert_equal at(23, 14), DeadlineClock.due_at(at(23, 10), 4)
  end

  # only 2h left on monday so the other 2h go into tuesday morning
  test "4 hours from monday 15:00 is due tuesday 11:00" do
    assert_equal at(24, 11), DeadlineClock.due_at(at(23, 15), 4)
  end

  # friday 15-17 is 2h, the weekend is skipped, then 2h on monday
  test "4 hours from friday 15:00 is due monday 11:00" do
    assert_equal at(30, 11), DeadlineClock.due_at(at(27, 15), 4)
  end

  # raised in the evening so the clock only starts tuesday at 9
  test "1 hour from monday 20:00 is due tuesday 10:00" do
    assert_equal at(24, 10), DeadlineClock.due_at(at(23, 20), 1)
  end

  # raised on a saturday so the clock starts monday at 9
  test "8 hours from saturday 12:00 is due monday 17:00" do
    assert_equal at(30, 17), DeadlineClock.due_at(at(28, 12), 8)
  end

  # a deadline of 0 hours makes no sense so the gem should complain
  test "zero hours raises an error" do
    assert_raises(ArgumentError) { DeadlineClock.due_at(at(23, 10), 0) }
  end

  private
    # quick way to make a time in november 2026, eg at(23, 10) is mon 23/11 at 10:00
    def at(day, hour)
      Time.new(2026, 11, day, hour, 0)
    end
end
