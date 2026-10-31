json.extract! ticket, :id, :title, :description, :ticket_type, :department, :category, :severity, :status, :created_at, :updated_at
json.url ticket_url(ticket, format: :json)
