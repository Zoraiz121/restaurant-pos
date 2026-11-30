class AddPhoneNumberAndAddressToRestaurants < ActiveRecord::Migration[7.2]
  def change
    add_column :restaurants, :phone_number, :string
    add_column :restaurants, :address, :text
  end
end
