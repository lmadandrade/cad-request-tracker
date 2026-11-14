# Ticket
# Version 1.0 - 14/11/2026 - Lucas Andrade
#
# A ticket is a request or escalation an employee raises for a department
# the rules below stop incomplete or misspelled tickets being saved

class Ticket < ApplicationRecord
  # every new ticket starts as Open, status only changes after its created
  attribute :status, :string, default: "Open"

  # The allowed values are kept in one place so the form and the
  # deadline calculation can reuse the same lists later

  TICKET_TYPES = [ "request", "escalation" ]
  DEPARTMENTS = [ "IT", "HR", "Finance", "Operations", "Compliance" ]
  SEVERITIES = [ "Low", "Normal", "High", "Critical" ]
  STATUSES = [ "Open", "In progress", "Needs info", "Resolved", "Rejected" ]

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
end
