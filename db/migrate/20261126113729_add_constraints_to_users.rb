
class AddConstraintsToUsers < ActiveRecord::Migration[7.2]
  def change
    change_column_null :users, :name, false
    change_column_null :users, :email, false
    change_column_null :users, :encrypted_password, false

    add_index :users, [ :restaurant_id, :email ], unique: true
  end
end
