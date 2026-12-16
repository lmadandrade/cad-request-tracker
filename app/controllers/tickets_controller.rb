# TicketsController
# Version 1.3 - 15/12/2026 - Lucas Andrade
#
# the pages and buttons for tickets
# a requester only gets their own tickets, only a reviewer can claim, change the status or delete

class TicketsController < ApplicationController
  before_action :set_ticket, only: %i[ show edit update destroy change_status claim ]
  # these three are reviewer only, a requester gets sent back with a message
  before_action :reviewers_only, only: %i[ destroy change_status claim ]
  # a requester can only open and edit what they submitted themselves
  before_action :own_ticket_only, only: %i[ show edit update ]

  # GET /tickets or /tickets.json
  def index
    # a requester only sees their own tickets, a reviewer sees everything
    @all_tickets = (requester? ? Ticket.where(submitted_by: current_name) : Ticket.all).order(created_at: :desc)
    # the totals always count everything, only the table gets filtered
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
    # name comes from the role menu, reviewer with no name is just Reviewer
    @ticket.submitted_by = current_name.presence || "Reviewer"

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

  # claiming needs a name so the ticket shows who has it
  def claim
    if @ticket.claim(params[:name])
      redirect_to @ticket, notice: "Ticket claimed.", status: :see_other
    else
      redirect_to @ticket, alert: "Type your name to claim the ticket.", status: :see_other
    end
  end

  # the status dropdown, the model decides if the change is ok
  def change_status
    if @ticket.change_status(params[:status], reason: params[:reason])
      redirect_to @ticket, notice: "Ticket status updated.", status: :see_other
    else
      redirect_to @ticket, alert: "Pick a different status. Rejecting also needs a reason.", status: :see_other
    end
  end

  private
    # Use callbacks to share common setup or constraints between actions.
    def set_ticket
      @ticket = Ticket.find(params.expect(:id))
    end

    # requester cant open someone elses ticket, even by typing the address in
    def own_ticket_only
      return if reviewer? || @ticket.submitted_by == current_name

      redirect_to tickets_path, alert: "You can only see tickets you submitted."
    end

    # status isnt in this list on purpose, it only changes through the buttons
    def ticket_params
      params.expect(ticket: [ :title, :description, :ticket_type, :department, :category, :severity ])
    end
end
