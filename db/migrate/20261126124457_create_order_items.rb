
class CreateOrderItems < ActiveRecord::Migration[7.2]
  def change
    create_table :order_items do |t|
      t.references :order, null: false, foreign_key: true
      t.references :menu_item, null: true, foreign_key: true
      t.string :item_name, null: false
      t.decimal :unit_price, precision: 10, scale: 2, null: false
      t.integer :quantity, null: false
      t.decimal :line_total, precision: 10, scale: 2, null: false

      t.timestamps
    end
  end
end
