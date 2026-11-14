# TicketTest
# Version 1.1 - 14/11/2026 - Lucas Andrade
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
end
