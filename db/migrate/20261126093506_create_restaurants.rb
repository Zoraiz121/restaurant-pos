class CreateRestaurants < ActiveRecord::Migration[7.2]
  def change
    create_table :restaurants do |t|
      t.string :name, null: false
      t.string :email, null: false

      t.timestamps
    end

    add_index :restaurants, :email, unique: true  
  end
end
