# MessagesController
# Version 1.1 - 15/12/2026 - Lucas Andrade
#
# saves a reply on a ticket, the Message model handles the status change
# who is writing comes from the role menu, not from the form

class MessagesController < ApplicationController
  def create
    ticket = Ticket.find(params.expect(:ticket_id))

    # requesters can only reply on their own tickets
    unless reviewer? || ticket.submitted_by == current_name
      redirect_to tickets_path, alert: "You can only reply on tickets you submitted."
      return
    end

    message = ticket.messages.build(message_params)
    # Reviewer or Requester, the model checks these
    message.author = current_role.capitalize

    if message.save
      redirect_to ticket, notice: "Reply sent.", status: :see_other
    else
      redirect_to ticket, alert: "Write a message before sending.", status: :see_other
    end
  end

  private
    # only the text comes from the form
    def message_params
      params.expect(message: [ :body ])
    end
end
