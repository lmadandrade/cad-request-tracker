class AddSubmittedByToTickets < ActiveRecord::Migration[8.1]
  def change
    add_column :tickets, :submitted_by, :string
  end
end
