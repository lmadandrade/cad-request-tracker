# MessageTest
# Version 1.0 - 14/12/2026 - Lucas Andrade
#
# messages are the conversation on a ticket, and sending one can change its status
# in the sample data ticket one is Open and ticket two is In progress

require "test_helper"

class MessageTest < ActiveSupport::TestCase
  test "a message cant be empty" do
    message = tickets(:one).messages.build(author: "Reviewer", body: "")
    assert_not message.valid?
  end

  test "the author must be Requester or Reviewer" do
    message = tickets(:one).messages.build(author: "Someone", body: "Hello")
    assert_not message.valid?
  end

  test "a reviewer reply makes the ticket Pending" do
    ticket = tickets(:two)
    ticket.messages.create!(author: "Reviewer", body: "Which folder do you need?")
    assert_equal "Pending", ticket.reload.status
  end

  test "a requester reply moves a Pending ticket back to In progress" do
    ticket = tickets(:two)
    ticket.update!(status: "Pending")
    ticket.messages.create!(author: "Requester", body: "The Finance folder")
    assert_equal "In progress", ticket.reload.status
  end

  # so a ticket doesnt get lost after its closed
  test "a requester message reopens a resolved ticket" do
    ticket = tickets(:two)
    ticket.update!(status: "Resolved")
    ticket.messages.create!(author: "Requester", body: "It stopped working again")
    assert_equal "Open", ticket.reload.status
  end

  test "a requester message reopens a rejected ticket" do
    ticket = tickets(:two)
    ticket.update!(status: "Rejected")
    ticket.messages.create!(author: "Requester", body: "I have the approval now")
    assert_equal "Open", ticket.reload.status
  end

  test "a reviewer message doesnt reopen a closed ticket" do
    ticket = tickets(:two)
    ticket.update!(status: "Resolved")
    ticket.messages.create!(author: "Reviewer", body: "Closing this now")
    assert_equal "Resolved", ticket.reload.status
  end

  test "a status change from a message goes in the history" do
    assert_difference "StatusChange.count", 1 do
      tickets(:two).messages.create!(author: "Reviewer", body: "Can you send a screenshot?")
    end
  end
end
