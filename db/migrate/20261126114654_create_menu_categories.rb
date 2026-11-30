
class CreateMenuCategories < ActiveRecord::Migration[7.2]
  def change
    create_table :menu_categories do |t|
      t.references :restaurant, null: false, foreign_key: true
      t.string :name, null: false
      t.text :description

      t.timestamps
    end

    add_index :menu_categories, [ :restaurant_id, :name ], unique: true
  end
end
