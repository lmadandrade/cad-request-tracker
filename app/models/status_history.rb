# StatusHistory
# Version 1.0 - 14/12/2026 - Lucas Andrade
#
# the observer (subscriber) for my tickets
# a ticket calls status_changed after it moves, and this saves one history line
# based on the Observer pattern from the design patterns class

class StatusHistory
  def status_changed(ticket, from_status, reason)
    ticket.status_changes.create!(from_status: from_status, to_status: ticket.status, reason: reason)
  end
end
