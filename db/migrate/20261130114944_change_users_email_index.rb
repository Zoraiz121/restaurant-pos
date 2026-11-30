class ChangeUsersEmailIndex < ActiveRecord::Migration[7.2]
  def change
    # Remove the old index that only enforced email uniqueness within each restaurant.
    remove_index :users, column: [ :restaurant_id, :email ]

    # Ensure that each email address can belong to only one user across the application.
    add_index :users, :email, unique: true
  end
end
