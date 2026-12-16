# Demo tickets
# Version 1.2 - 16/12/2026 - Lucas Andrade
#
# made up tickets so the app has something realistic to show in the demo
# covers every department, severity and status so all the badge colours show up
# every ticket has a submitted_by name so the requester role has something to show
# load them with: bin/rails db:seed

# note is only used for the Pending and Rejected tickets (the reviewer question and the reject reason)
demo_tickets = [
  { title: "Laptop wont turn on", submitted_by: "Lucas", description: "My work laptop shows a black screen since this morning, tried charging it overnight.", ticket_type: "request", department: "IT", category: "Hardware", severity: "High", status: "Open" },
  { title: "No access to the shared drive", submitted_by: "Aoife Murphy", description: "Started in the team last week and still cant open the Finance shared folder.", ticket_type: "request", department: "IT", category: "Access", severity: "Normal", status: "In progress" },
  { title: "Overtime missing from payslip", submitted_by: "Conor Walsh", description: "My October overtime (6 hours) isnt on this months payslip.", ticket_type: "escalation", department: "HR", category: "Payroll", severity: "High", status: "Pending", note: "Can you send me the timesheet that shows the 6 hours?" },
  { title: "Annual leave balance looks wrong", submitted_by: "Lucas", description: "The HR portal shows 12 days left but I think it should be 15.", ticket_type: "request", department: "HR", category: "Leave", severity: "Low", status: "Resolved" },
  { title: "Expense claim rejected twice", submitted_by: "Aoife Murphy", description: "Client dinner receipt keeps getting rejected, the amount is under the limit.", ticket_type: "escalation", department: "Finance", category: "Expenses", severity: "Normal", status: "Open" },
  { title: "Supplier invoice overdue", submitted_by: "Conor Walsh", description: "Our cleaning supplier says their September invoice still hasnt been paid.", ticket_type: "escalation", department: "Finance", category: "Invoices", severity: "Critical", status: "In progress" },
  { title: "Air conditioning broken on floor 3", submitted_by: "Lucas", description: "Its really hot in the open plan area and people are moving desks.", ticket_type: "request", department: "Operations", category: "Facilities", severity: "Normal", status: "Open" },
  { title: "Customer data sent to wrong email", submitted_by: "Aoife Murphy", description: "A report with customer names went to an external address by mistake.", ticket_type: "escalation", department: "Compliance", category: "Data protection", severity: "Critical", status: "Open" },
  { title: "Request for a new parking policy", submitted_by: "Conor Walsh", description: "Can we get a written policy for the staff car park, its first come first served right now.", ticket_type: "request", department: "Compliance", category: "Policy", severity: "Low", status: "Rejected", note: "Policy requests have to go through the facilities manager first." }
]

# find_or_initialize_by only makes a new ticket if theres none with that title yet
# so running db:seed again doesnt make duplicates
demo_tickets.each do |details|
  ticket = Ticket.find_or_initialize_by(title: details[:title])
  # tickets that already exist are left alone
  next unless ticket.new_record?

  # every ticket starts as Open like a real one
  ticket.assign_attributes(details.except(:status, :note))
  ticket.save!
  next if details[:status] == "Open"

  # then it moves the real way so the history and the conversation get filled in
  ticket.claim("Lucas Andrade")
  case details[:status]
  when "Pending"
    # a reviewer question makes the ticket Pending by itself
    ticket.messages.create!(author: "Reviewer", body: details[:note])
  when "Resolved"
    ticket.change_status("Resolved")
  when "Rejected"
    # rejecting needs a reason, it also goes in the conversation
    ticket.change_status("Rejected", reason: details[:note])
  end
end
