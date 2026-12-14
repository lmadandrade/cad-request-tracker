class RenameNeedsInfoToPending < ActiveRecord::Migration[8.1]
  # tickets saved before the rename still have the old words, so I update them
  def up
    execute "UPDATE tickets SET status = 'Pending' WHERE status = 'Needs info'"
    execute "UPDATE status_changes SET from_status = 'Pending' WHERE from_status = 'Needs info'"
    execute "UPDATE status_changes SET to_status = 'Pending' WHERE to_status = 'Needs info'"
  end

  # nothing to undo, the old name isnt allowed anymore
  def down
  end
end
