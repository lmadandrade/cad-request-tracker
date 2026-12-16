# Ticket
# Version 1.7 - 15/12/2026 - Lucas Andrade
#
# A ticket is a request or escalation an employee raises for a department
# the rules below stop incomplete or misspelled tickets being saved

class Ticket < ApplicationRecord
  # one line for every status change, deleted together with the ticket
  has_many :status_changes, dependent: :destroy
  # the conversation on the ticket
  has_many :messages, dependent: :destroy

  # every new ticket starts as Open, status only changes after its created
  attribute :status, :string, default: "Open"

  # The allowed values are kept in one place so the form and the
  # deadline calculation can reuse the same lists later

  TICKET_TYPES = [ "request", "escalation" ]
  DEPARTMENTS = [ "IT", "HR", "Finance", "Operations", "Compliance" ]
  SEVERITIES = [ "Low", "Normal", "High", "Critical" ]
  STATUSES = [ "Open", "In progress", "Pending", "Resolved", "Rejected" ]

  # how many working hours each severity gets before the ticket is due (demo values for now)
  HOURS_BY_SEVERITY = { "Critical" => 4, "High" => 8, "Normal" => 24, "Low" => 40 }

  # every ticket needs a short title and the details

  validates :title, presence: true, length: { maximum: 100 }
  validates :description, presence: true

  # Categories depend on the department (for now it just can't be empty)

  validates :category, presence: true

  # these must match one of the lists above, so a typo is refused
  # an empty value isnt in the list either, so this makes them required

  validates :ticket_type, inclusion: { in: TICKET_TYPES, message: "must be chosen" }
  validates :department, inclusion: { in: DEPARTMENTS, message: "must be chosen" }
  validates :severity, inclusion: { in: SEVERITIES, message: "must be chosen" }
    validates :status, inclusion: { in: STATUSES }

  # the name of whoever claimed it, there are no logins so they type it
  validates :assignee, length: { maximum: 50 }

  # who submitted the ticket, comes from the role menu
  # only checked on create so the old tickets with no name can still be edited
  validates :submitted_by, presence: true, length: { maximum: 50 }, on: :create

  # asks my deadline_clock gem when the ticket is due
  # the clock starts when the ticket was created, so an unsaved ticket has no due date yet
  def due_at
    return nil if created_at.blank?

    DeadlineClock.due_at(created_at, HOURS_BY_SEVERITY.fetch(severity))
  end

  # how the deadline is going right now
  # the pages use the real time, the tests pass in their own "now"
  def deadline_status(now = Time.current)
    return nil if created_at.blank?

    # Paused is only a label for now, the due date doesnt move yet
    return "Paused" if status == "Pending"
    return "Closed" if closed?

    DeadlineClock.status(created_at, HOURS_BY_SEVERITY.fetch(severity), now)
  end

  def closed?
    [ "Resolved", "Rejected" ].include?(status)
  end

  # an Open ticket has nobody on it, any other status means somebody claimed it
  def claimed?
    status != "Open"
  end


  # claiming saves who is working on it and starts the work
  def claim(name)
    return false if claimed? || name.blank?

    self.assignee = name.strip
    change_status("In progress")
  end

  # moves to any status, the history gets written by the observer
  # rejecting is the only one that needs a reason
  def change_status(new_status, reason: nil)
    return false if new_status == status
    return false if new_status == "Rejected" && reason.blank?

    old_status = status
    # back to Open means its free for someone else
    self.assignee = nil if new_status == "Open"
    return false unless update(status: new_status)

    observers.each { |observer| observer.status_changed(self, old_status, reason) }

    # the requester should see why, so the reason goes in the conversation too
    messages.create!(author: "Reviewer", body: reason) if new_status == "Rejected"
    true
  end

  # Observer pattern: anything in this list gets told when the status changes
  def add_observer(observer)
    observers << observer
  end

  private

  # the history writer is always subscribed
  def observers
    @observers ||= [ StatusHistory.new ]
  end
end
