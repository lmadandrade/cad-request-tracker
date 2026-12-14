# MessagesController
# Version 1.0 - 14/12/2026 - Lucas Andrade
#
# saves a reply on a ticket, the Message model handles the status change

class MessagesController < ApplicationController
  def create
    ticket = Ticket.find(params.expect(:ticket_id))
    message = ticket.messages.build(message_params)

    if message.save
      redirect_to ticket, notice: "Reply sent.", status: :see_other
    else
      redirect_to ticket, alert: "Write a message before sending.", status: :see_other
    end
  end

  private
    def message_params
      params.expect(message: [ :author, :body ])
    end
end
