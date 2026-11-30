class CreateUsers < ActiveRecord::Migration[7.2]
  def change
    create_table :users do |t|
      t.references :restaurant, null: false, foreign_key: true
      t.references :role, null: false, foreign_key: true
      t.string :name
      t.string :email
      t.string :encrypted_password

      t.timestamps
    end
  end
end
