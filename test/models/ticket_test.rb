# TicketTest
# Version 1.4 - 14/12/2026 - Lucas Andrade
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

  # deadline status of a ticket
  # these use a Normal ticket from mon 23/11 10:00, so its due thu 26/11 10:00
  # I pass in the "now" time so the result is the same whatever day I run them
  def normal_ticket(status)
    Ticket.new(severity: "Normal", status: status, created_at: Time.zone.local(2026, 11, 23, 10, 0))
  end

  test "an unsaved ticket has no deadline status" do
    assert_nil Ticket.new(severity: "Normal").deadline_status
  end

  # waiting on the employee, so it shouldnt show as late
  test "a ticket that needs info shows Paused" do
    now = Time.zone.local(2026, 11, 27, 10, 0)
    assert_equal "Paused", normal_ticket("Needs info").deadline_status(now)
  end

  # finished tickets dont have a running deadline anymore
  test "a resolved ticket shows Closed" do
    now = Time.zone.local(2026, 11, 27, 10, 0)
    assert_equal "Closed", normal_ticket("Resolved").deadline_status(now)
  end

  test "a rejected ticket shows Closed" do
    now = Time.zone.local(2026, 11, 27, 10, 0)
    assert_equal "Closed", normal_ticket("Rejected").deadline_status(now)
  end

  # tue 10:00, still 16 working hours left
  test "an open ticket with plenty of time is On track" do
    now = Time.zone.local(2026, 11, 24, 10, 0)
    assert_equal "On track", normal_ticket("Open").deadline_status(now)
  end

  # wed 15:00, only 3 working hours left (less than a quarter of 24)
  test "a ticket close to its due time is At risk" do
    now = Time.zone.local(2026, 11, 25, 15, 0)
    assert_equal "At risk", normal_ticket("In progress").deadline_status(now)
  end

  # thu 11:00, one hour after it was due
  test "a ticket past its due time is Overdue" do
    now = Time.zone.local(2026, 11, 26, 11, 0)
    assert_equal "Overdue", normal_ticket("In progress").deadline_status(now)
  end


  # moving a ticket through its statuses
  # in the sample data ticket one is Open and ticket two is In progress
  test "claiming an open ticket moves it to In progress" do
    ticket = tickets(:one)
    assert ticket.claim
    assert_equal "In progress", ticket.reload.status
  end

  test "a ticket that isnt open cant be claimed" do
    assert_not tickets(:two).claim
  end

  test "a ticket in progress can be resolved" do
    ticket = tickets(:two)
    assert ticket.resolve
    assert_equal "Resolved", ticket.reload.status
  end

  # someone has to claim it first
  test "an open ticket cant be resolved" do
    ticket = tickets(:one)
    assert_not ticket.resolve
    assert_equal "Open", ticket.reload.status
  end

  test "a ticket in progress can be rejected with a reason" do
    ticket = tickets(:two)
    assert ticket.reject("Already reported in another ticket")
    assert_equal "Rejected", ticket.reload.status
  end

  # the employee should always know why it was rejected
  test "rejecting without a reason is refused" do
    ticket = tickets(:two)
    assert_not ticket.reject("")
    assert_equal "In progress", ticket.reload.status
  end

  # the reviewer can wait for the employee, and the reply sends it back
  test "a ticket in progress can ask for more information" do
    ticket = tickets(:two)
    assert ticket.ask_for_info
    assert_equal "Needs info", ticket.reload.status
  end

  test "replying moves a Needs info ticket back to In progress" do
    ticket = tickets(:two)
    ticket.ask_for_info
    assert ticket.reply
    assert_equal "In progress", ticket.reload.status
  end

  test "cant reply to a ticket that isnt waiting for information" do
    assert_not tickets(:one).reply
  end
end
