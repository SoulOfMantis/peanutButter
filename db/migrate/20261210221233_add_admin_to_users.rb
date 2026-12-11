class AddAdminToUsers < ActiveRecord::Migration[8.1]
  def change
    add_column :users, :is_admin, :boolean
    change_column_default :users, :is_admin, false
  end
end
