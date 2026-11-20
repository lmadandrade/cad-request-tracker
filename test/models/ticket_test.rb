# TicketTest
# Version 1.2 - 20/11/2026 - Lucas Andrade
#
# Unit tests for the Ticket model. Each test breaks one field on a
# valid ticket and checks the model refuses it, so bad data never
# reaches the DB

require "test_helper"

class TicketTest < ActiveSupport::TestCase
  # I start every test from a valid sample ticket and change one thing
  setup do
    @ticket = tickets(:one)
  end

  test "sample ticket is valid" do
    # if this fails, the sample data is wrong, not the rules
    assert @ticket.valid?
  end

  test "title is required" do
    @ticket.title = ""
    assert_not @ticket.valid?
    assert @ticket.errors[:title].any?
  end

  test "title cannot be longer than 100 characters" do
    # a title should be a short summary, the details go in the description
    @ticket.title = "a" * 101
    assert_not @ticket.valid?
    assert @ticket.errors[:title].any?
  end

  test "description is required" do
    # a reviewer cant act on a ticket with no details
    @ticket.description = ""
    assert_not @ticket.valid?
    assert @ticket.errors[:description].any?
  end

  test "ticket type must be request or escalation" do
    @ticket.ticket_type = "complaint"
    assert_not @ticket.valid?
    assert @ticket.errors[:ticket_type].any?
  end

  test "department must be one of the five departments" do
    @ticket.department = "Marketing"
    assert_not @ticket.valid?
    assert @ticket.errors[:department].any?
  end

  test "category is required" do
    @ticket.category = ""
    assert_not @ticket.valid?
    assert @ticket.errors[:category].any?
  end

  test "severity must be Low, Normal, High or Critical" do
    # the deadline calculation depend on these exact values
    @ticket.severity = "Urgent"
    assert_not @ticket.valid?
    assert @ticket.errors[:severity].any?
  end

  test "status must be one of the five ticket statuses" do
    @ticket.status = "Closed"
    assert_not @ticket.valid?
    assert @ticket.errors[:status].any?
  end

  # new tickets should always start as Open, nobody picks the status when creating one
  test "a new ticket starts as Open" do
    assert_equal "Open", Ticket.new.status
  end

  # due dates come from my deadline_clock gem (the clock starts when the ticket was created)
  # all tests start on mon 23/11/2026 at 10:00
  test "a Critical ticket created monday 10:00 is due monday 14:00" do
    ticket = Ticket.new(severity: "Critical", created_at: Time.zone.local(2026, 11, 23, 10, 0))
    assert_equal Time.zone.local(2026, 11, 23, 14, 0), ticket.due_at
  end

  test "a High ticket created monday 10:00 is due tuesday 10:00" do
    ticket = Ticket.new(severity: "High", created_at: Time.zone.local(2026, 11, 23, 10, 0))
    assert_equal Time.zone.local(2026, 11, 24, 10, 0), ticket.due_at
  end

  test "a Normal ticket created monday 10:00 is due thursday 10:00" do
    ticket = Ticket.new(severity: "Normal", created_at: Time.zone.local(2026, 11, 23, 10, 0))
    assert_equal Time.zone.local(2026, 11, 26, 10, 0), ticket.due_at
  end

  test "a Low ticket created monday 10:00 is due the next monday 10:00" do
    ticket = Ticket.new(severity: "Low", created_at: Time.zone.local(2026, 11, 23, 10, 0))
    assert_equal Time.zone.local(2026, 11, 30, 10, 0), ticket.due_at
  end

  # a ticket that isnt saved yet has no created_at, so no due date yet either
  test "an unsaved ticket has no due date" do
    assert_nil Ticket.new(severity: "Normal").due_at
  end
end
