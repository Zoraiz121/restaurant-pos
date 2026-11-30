
class CreateOrders < ActiveRecord::Migration[7.2]
  def change
    create_table :orders do |t|
      t.references :restaurant, null: false, foreign_key: true
      t.references :user, null: false, foreign_key: true
      t.string :status, null: false, default: "pending"
      t.text :notes
      t.decimal :total_amount, precision: 10, scale: 2, null: false

      t.timestamps
    end
  end
end
