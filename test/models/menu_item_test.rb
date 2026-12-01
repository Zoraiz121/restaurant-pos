require "test_helper"

class MenuItemTest < ActiveSupport::TestCase
  setup do
    @menu_item = menu_items(:chicken_burger)
  end

  test "valid menu item" do
    assert @menu_item.valid?
  end

  test "requires a name" do
    @menu_item.name = nil

    assert_not @menu_item.valid?
    assert @menu_item.errors.added?(:name, :blank)
  end

  test "requires a menu category" do
    @menu_item.menu_category = nil

    assert_not @menu_item.valid?
    assert @menu_item.errors[:menu_category].present?
  end

  test "requires a price" do
    @menu_item.price = nil

    assert_not @menu_item.valid?
    assert @menu_item.errors.added?(:price, :blank)
  end

  test "rejects negative price" do
    @menu_item.price = -100

    assert_not @menu_item.valid?
    assert @menu_item.errors[:price].present?
  end

  test "allows zero price" do
    @menu_item.price = 0

    assert @menu_item.valid?
  end

  test "allows positive price" do
    @menu_item.price = 750.50

    assert @menu_item.valid?
  end

  test "requires availability status" do
    @menu_item.availability_status = nil

    assert_not @menu_item.valid?
    assert @menu_item.errors.added?(
      :availability_status,
      :blank
    )
  end

  test "rejects invalid availability status" do
    @menu_item.availability_status = "invalid"

    assert_not @menu_item.valid?
    assert @menu_item.errors.of_kind?(
      :availability_status,
      :inclusion
    )
  end

  test "allows all supported availability statuses" do
    %w[
      available
      unavailable
      temporarily_unavailable
    ].each do |status|
      @menu_item.availability_status = status

      assert @menu_item.valid?,
        "#{status} should be valid"
    end
  end

  test "prevents deletion when order items exist" do
    assert_no_difference "MenuItem.count" do
      assert_not @menu_item.destroy
    end

    assert @menu_item.errors[:base].present?
    assert MenuItem.exists?(@menu_item.id)
    assert OrderItem.exists?(order_items(:order_item_a).id)
  end

  test "allows deletion when no order items exist" do
    menu_item = menu_items(:unprotected_item)

    assert_difference "MenuItem.count", -1 do
      assert menu_item.destroy
    end

    assert_not MenuItem.exists?(menu_item.id)
  end
end
