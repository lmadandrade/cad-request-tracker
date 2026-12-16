# the json for one ticket, the show page and the list both use this
# assignee, submitted_by and the two deadline fields were added so the api shows everything the page does
json.extract! ticket, :id, :title, :description, :ticket_type, :department, :category, :severity, :status, :assignee, :submitted_by, :created_at, :updated_at
# these two are worked out by my deadline_clock gem
json.due_at ticket.due_at
json.deadline_status ticket.deadline_status
json.url ticket_url(ticket, format: :json)
