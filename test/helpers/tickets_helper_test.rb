# TicketsHelperTest
# Version 1.1 - 03/12/2026 - Lucas Andrade
#
# tests for the badge colours on the list and detail pages
# each severity and status gets its own bootstrap colour so you can spot them quick

require "test_helper"

class TicketsHelperTest < ActionView::TestCase
  # critical is the most urgent so it should be red
  test "critical severity gets a red badge" do
    assert_equal "badge text-bg-danger", severity_badge_class("Critical")
  end

  # low is the least urgent: green
  test "low severity gets a green badge" do
    assert_equal "badge text-bg-success", severity_badge_class("Low")
  end

  # a new unclaimed ticket shows light blue
  test "open status gets a light blue badge" do
    assert_equal "badge text-bg-info", status_badge_class("Open")
  end

  # finished tickets show green
  test "resolved status gets a green badge" do
    assert_equal "badge text-bg-success", status_badge_class("Resolved")
  end

  # if a value isnt in the lists the page still works, it just gets a plain badge
  test "unknown value gets a plain light badge" do
    assert_equal "badge text-bg-light", status_badge_class("Something else")
  end

  # deadline badges work like a traffic light
  test "on track deadline gets a green badge" do
    assert_equal "badge text-bg-success", deadline_badge_class("On track")
  end

  test "at risk deadline gets a yellow badge" do
    assert_equal "badge text-bg-warning", deadline_badge_class("At risk")
  end

  test "overdue deadline gets a red badge" do
    assert_equal "badge text-bg-danger", deadline_badge_class("Overdue")
  end

  # paused and closed arent urgent so they stay quiet colours
  test "paused deadline gets a grey badge" do
    assert_equal "badge text-bg-secondary", deadline_badge_class("Paused")
  end

  test "closed deadline gets a dark badge" do
    assert_equal "badge text-bg-dark", deadline_badge_class("Closed")
  end

  test "initials come from the first two names" do
    assert_equal "LA", initials("lucas andrade")
  end
end
