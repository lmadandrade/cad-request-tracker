# TicketsHelper
# Version 1.0 - 15/11/2026 - Lucas Andrade
#
# picks the bootstrap badge colour for severity and status
# used on the ticket list and the detail page so the colours always match

module TicketsHelper
  # most urgent = red / least urgent = green
  SEVERITY_COLOURS = { "Low" => "success", "Normal" => "secondary", "High" => "warning", "Critical" => "danger" }

  # follows a ticket from new (blue) to finished (green or dark)
  STATUS_COLOURS = { "Open" => "info", "In progress" => "primary", "Needs info" => "warning", "Resolved" => "success", "Rejected" => "dark" }

  # fetch gives back "light" if the value isnt in the list, so the page never crashes
  def severity_badge_class(severity)
    "badge text-bg-#{SEVERITY_COLOURS.fetch(severity, "light")}"
  end

  def status_badge_class(status)
    "badge text-bg-#{STATUS_COLOURS.fetch(status, "light")}"
  end
end
