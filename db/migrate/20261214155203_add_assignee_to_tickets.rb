class AddAssigneeToTickets < ActiveRecord::Migration[8.1]
  def change
    add_column :tickets, :assignee, :string
  end
end
