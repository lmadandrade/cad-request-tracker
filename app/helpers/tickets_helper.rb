# TicketsHelper
# Version 1.1 - 03/12/2026 - Lucas Andrade
#
# picks the bootstrap badge colour for severity, status and deadline
# used on the ticket list and the detail page so the colours always match

module TicketsHelper
  # most urgent = red / least urgent = green
  SEVERITY_COLOURS = { "Low" => "success", "Normal" => "secondary", "High" => "warning", "Critical" => "danger" }

  # follows a ticket from new (blue) to finished (green or dark)
  STATUS_COLOURS = { "Open" => "info", "In progress" => "primary", "Pending" => "warning", "Resolved" => "success", "Rejected" => "dark" }

  # traffic light for the deadline, paused and closed stay quiet
  DEADLINE_COLOURS = { "On track" => "success", "At risk" => "warning", "Overdue" => "danger", "Paused" => "secondary", "Closed" => "dark" }

  # fetch gives back "light" if the value isnt in the list, so the page never crashes
  def severity_badge_class(severity)
    "badge text-bg-#{SEVERITY_COLOURS.fetch(severity, "light")}"
  end

  def status_badge_class(status)
    "badge text-bg-#{STATUS_COLOURS.fetch(status, "light")}"
  end

  def deadline_badge_class(deadline_status)
    "badge text-bg-#{DEADLINE_COLOURS.fetch(deadline_status, "light")}"
  end

  # "Lucas Andrade" becomes LA, for the little circle on the ticket page
  def initials(name)
    name.split.first(2).map { |word| word[0] }.join.upcase
  end
end
