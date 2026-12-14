# Ticket
# Version 1.5 - 14/12/2026 - Lucas Andrade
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

  validates :ticket_type, inclusion: { in: TICKET_TYPES }
  validates :department, inclusion: { in: DEPARTMENTS }
  validates :severity, inclusion: { in: SEVERITIES }
  validates :status, inclusion: { in: STATUSES }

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
    return "Closed" if [ "Resolved", "Rejected" ].include?(status)

    DeadlineClock.status(created_at, HOURS_BY_SEVERITY.fetch(severity), now)
  end

  # the moves a ticket can make
  # each one returns false if the move isnt allowed, and nothing changes
  def claim
    move_to("In progress", from: "Open")
  end
  # waiting on the employee, the deadline shows Paused meanwhile
  def ask_for_info
    move_to("Pending", from: "In progress")
  end

  def reply
    move_to("In progress", from: "Pending")
  end

  def resolve
    move_to("Resolved", from: "In progress")
  end

  # rejecting always needs a reason
  def reject(reason)
    return false if reason.blank?

    move_to("Rejected", from: "In progress", reason: reason)
  end

    def closed?
    [ "Resolved", "Rejected" ].include?(status)
  end

  # moves to any status, the history gets written by the observer
  # rejecting is the only one that needs a reason
  def change_status(new_status, reason: nil)
    return false if new_status == status
    return false if new_status == "Rejected" && reason.blank?

    old_status = status
    return false unless update(status: new_status)

    observers.each { |observer| observer.status_changed(self, old_status, reason) }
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

  # only changes the status when the ticket is where I expect it to be
  def move_to(new_status, from:, reason: nil)
    return false unless status == from
    return false unless update(status: new_status)

    observers.each { |observer| observer.status_changed(self, from, reason) }
    true
  end
end
