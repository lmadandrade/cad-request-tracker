# Message
# Version 1.0 - 14/12/2026 - Lucas Andrade
#
# one message in the conversation on a ticket
# sending a message can change the ticket status by itself

class Message < ApplicationRecord
  belongs_to :ticket

  # there are no logins, so the person picks which side they are writing as
  AUTHORS = [ "Requester", "Reviewer" ]

  validates :author, inclusion: { in: AUTHORS }
  validates :body, presence: true

  # runs right after a new message is saved
  after_create :update_ticket_status

  private

  def update_ticket_status
    new_status = author == "Reviewer" ? status_after_reviewer : status_after_requester
    ticket.change_status(new_status) if new_status
  end

  # the reviewer answered, so now we wait for the requester
  def status_after_reviewer
    "Pending" unless ticket.closed?
  end

  # a closed ticket opens again so it doesnt get lost
  def status_after_requester
    return "Open" if ticket.closed?

    "In progress" if ticket.status == "Pending"
  end
end
