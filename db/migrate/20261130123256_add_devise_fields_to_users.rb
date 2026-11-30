class AddDeviseFieldsToUsers < ActiveRecord::Migration[7.2]
  def change
    # Required by Devise Recoverable for password reset functionality.
    add_column :users, :reset_password_token, :string
    add_column :users, :reset_password_sent_at, :datetime

    # Required by Devise Rememberable for remembering logged-in users.
    add_column :users, :remember_created_at, :datetime

    # Prevent duplicate password reset tokens.
    add_index :users, :reset_password_token, unique: true
  end
end
