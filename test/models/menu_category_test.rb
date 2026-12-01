require "test_helper"

class MenuCategoryTest < ActiveSupport::TestCase
  setup do
    @restaurant = restaurants(:restaurant_a)
    @category = menu_categories(:burgers)
  end

  test "valid menu category" do
    assert @category.valid?
  end

  test "requires a name" do
    @category.name = nil

    assert_not @category.valid?
    assert @category.errors.added?(:name, :blank)
  end

  test "requires a restaurant" do
    @category.restaurant = nil

    assert_not @category.valid?
    assert @category.errors[:restaurant].present?
  end

  test "rejects duplicate name within same restaurant" do
    duplicate = MenuCategory.new(
      restaurant: @restaurant,
      name: @category.name
    )

    assert_not duplicate.valid?
    assert duplicate.errors.of_kind?(:name, :taken)
  end

  test "allows same name in different restaurants" do
    category = MenuCategory.new(
      restaurant: restaurants(:restaurant_b),
      name: @category.name
    )

    assert category.valid?
  end

  test "prevents deletion when menu items exist" do
    assert_no_difference "MenuCategory.count" do
      assert_not @category.destroy
    end

    assert @category.errors[:base].present?
    assert MenuCategory.exists?(@category.id)
    assert MenuItem.exists?(menu_items(:chicken_burger).id)
  end

  test "allows deletion of empty category" do
    category = menu_categories(:empty_category)

    assert_difference "MenuCategory.count", -1 do
      assert category.destroy
    end

    assert_not MenuCategory.exists?(category.id)
  end
end
