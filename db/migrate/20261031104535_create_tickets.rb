class CreateTickets < ActiveRecord::Migration[8.1]
  def change
    create_table :tickets do |t|
      t.string :title
      t.text :description
      t.string :ticket_type
      t.string :department
      t.string :category
      t.string :severity
      t.string :status

      t.timestamps
    end
  end
end
