# DeadlineClockStatusTest / Version 1.0 - 24/11/2026 - Lucas Andrade
# tests for the deadline status in my deadline_clock gem (On track, At risk, Overdue)
# example ticket used in all of them: Normal severity = 24 working hours
# raised Monday 23/11 at 10:00 so its due Thursday 26/11 at 10:00 (only mon-fri 9 to 17 counts)
# at risk = less than 25% of the time left, 25% of 24h is 6 working hours

require "test_helper"

class DeadlineClockStatusTest < ActiveSupport::TestCase
  # same start and hours for every test
  def setup
    @start = Time.new(2026, 11, 23, 10, 0, 0, "+00:00")
    @hours = 24
  end

  test "plenty of time left is on track" do
    # tuesday 10:00, still 15 working hours left
    now = Time.new(2026, 11, 24, 10, 0, 0, "+00:00")
    assert_equal "On track", DeadlineClock.status(@start, @hours, now)
  end

  test "exactly 25 percent left is still on track" do
    # wednesday 12:00, 6 hours left which is not less than 6
    now = Time.new(2026, 11, 25, 12, 0, 0, "+00:00")
    assert_equal "On track", DeadlineClock.status(@start, @hours, now)
  end

  test "less than 25 percent left is at risk" do
    # wednesday 13:00, only 5 working hours left
    now = Time.new(2026, 11, 25, 13, 0, 0, "+00:00")
    assert_equal "At risk", DeadlineClock.status(@start, @hours, now)
  end

  test "night time does not count as time used" do
    # tuesday 22:00, the night doesnt count so wed (8h) + thu morning (1h) = 9h left
    now = Time.new(2026, 11, 24, 22, 0, 0, "+00:00")
    assert_equal "On track", DeadlineClock.status(@start, @hours, now)
  end

  test "half an hour before the due time is at risk" do
    now = Time.new(2026, 11, 26, 9, 30, 0, "+00:00")
    assert_equal "At risk", DeadlineClock.status(@start, @hours, now)
  end

  test "after the due time is overdue" do
    # thursday 11:00, one hour past the due time
    now = Time.new(2026, 11, 26, 11, 0, 0, "+00:00")
    assert_equal "Overdue", DeadlineClock.status(@start, @hours, now)
  end
end
