# TicketsController
# Version 1.1 - 14/12/2026 - Lucas Andrade
#
# the pages and buttons for tickets

class TicketsController < ApplicationController
  before_action :set_ticket, only: %i[ show edit update destroy claim ask_for_info reply resolve reject ]

  # GET /tickets or /tickets.json
  def index
    # the totals always count everything, only the table gets filtered
    @all_tickets = Ticket.all
    @tickets = @all_tickets
    @tickets = @all_tickets.where(status: params[:status]) if params[:status].present?
  end

  # GET /tickets/1 or /tickets/1.json
  def show
  end

  # GET /tickets/new
  def new
    @ticket = Ticket.new
  end

  # GET /tickets/1/edit
  def edit
  end

  # POST /tickets or /tickets.json
  def create
    @ticket = Ticket.new(ticket_params)

    respond_to do |format|
      if @ticket.save
        format.html { redirect_to @ticket, notice: "Ticket was successfully created." }
        format.json { render :show, status: :created, location: @ticket }
      else
        format.html { render :new, status: :unprocessable_content }
        format.json { render json: @ticket.errors, status: :unprocessable_content }
      end
    end
  end

  # PATCH/PUT /tickets/1 or /tickets/1.json
  def update
    respond_to do |format|
      if @ticket.update(ticket_params)
        format.html { redirect_to @ticket, notice: "Ticket was successfully updated.", status: :see_other }
        format.json { render :show, status: :ok, location: @ticket }
      else
        format.html { render :edit, status: :unprocessable_content }
        format.json { render json: @ticket.errors, status: :unprocessable_content }
      end
    end
  end

  # DELETE /tickets/1 or /tickets/1.json
  def destroy
    @ticket.destroy!

    respond_to do |format|
      format.html { redirect_to tickets_path, notice: "Ticket was successfully destroyed.", status: :see_other }
      format.json { head :no_content }
    end
  end

  # the status buttons, the model decides if the move is allowed
  def claim
    after_move(@ticket.claim)
  end

  def ask_for_info
    after_move(@ticket.ask_for_info)
  end

  def reply
    after_move(@ticket.reply)
  end

  def resolve
    after_move(@ticket.resolve)
  end

  def reject
    after_move(@ticket.reject(params[:reason]))
  end

  private
    # Use callbacks to share common setup or constraints between actions.
    def set_ticket
      @ticket = Ticket.find(params.expect(:id))
    end

    # status isnt in this list on purpose, it only changes through the buttons
    def ticket_params
      params.expect(ticket: [ :title, :description, :ticket_type, :department, :category, :severity ])
    end

    # goes back to the ticket with a green or red message
    def after_move(moved)
      if moved
        redirect_to @ticket, notice: "Ticket status updated.", status: :see_other
      else
        redirect_to @ticket, alert: "That move isnt allowed. Rejecting also needs a reason.", status: :see_other
      end
    end
end
