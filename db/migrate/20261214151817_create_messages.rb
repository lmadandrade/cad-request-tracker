class CreateMessages < ActiveRecord::Migration[8.1]
  def change
    create_table :messages do |t|
      t.references :ticket, null: false, foreign_key: true
      t.string :author
      t.text :body

      t.timestamps
    end
  end
end
