require "test_helper"

class MenuItemsTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers

  setup do
    @owner = users(:owner_a)
    @manager = users(:manager_a)
    @staff = users(:staff_a)

    @category = menu_categories(:burgers)
    @other_category = menu_categories(:pizza)
    @empty_category = menu_categories(:empty_category)

    @menu_item = menu_items(:chicken_burger)
    @other_item = menu_items(:cheese_pizza)
    @unprotected_item = menu_items(:unprotected_item)
  end

  test "guest is redirected to login" do
    get menu_category_menu_items_path(@category)

    assert_response :see_other
    assert_redirected_to new_user_session_path
  end

  test "owner can access menu item index" do
    sign_in @owner

    get menu_category_menu_items_path(@category)

    assert_response :success
  end

  test "manager can access menu item index" do
    sign_in @manager

    get menu_category_menu_items_path(@category)

    assert_response :success
  end

  test "staff cannot access menu item index" do
    sign_in @staff

    get menu_category_menu_items_path(@category)

    assert_response :not_found
  end

  test "owner can view own menu item" do
    sign_in @owner

    get menu_category_menu_item_path(@category, @menu_item)

    assert_response :success
  end

  test "owner can access new menu item form" do
    sign_in @owner

    get new_menu_category_menu_item_path(@category)

    assert_response :success
  end

  test "owner can access edit menu item form" do
    sign_in @owner

    get edit_menu_category_menu_item_path(@category, @menu_item)

    assert_response :success
  end

  test "owner cannot access foreign category menu" do
    sign_in @owner

    get menu_category_menu_items_path(@other_category)

    assert_response :not_found
  end

  test "owner cannot view foreign menu item" do
    sign_in @owner

    get menu_category_menu_item_path(@other_category, @other_item)

    assert_response :not_found
  end

  test "owner cannot access item through incorrect category" do
    sign_in @owner

    get menu_category_menu_item_path(@empty_category, @menu_item)

    assert_response :not_found
  end

  test "owner can create menu item" do
    sign_in @owner

    assert_difference "MenuItem.count", 1 do
      post menu_category_menu_items_path(@category), params: {
        menu_item: {
          name: "Fish Burger",
          description: "Fresh fish burger",
          price: 650,
          availability_status: "available"
        }
      }
    end

    item = @category.menu_items.find_by!(name: "Fish Burger")

    assert_equal 650, item.price
    assert_equal @category.id, item.menu_category_id
    assert_redirected_to menu_category_menu_items_path(@category)
  end

  test "owner cannot create invalid menu item" do
    sign_in @owner

    assert_no_difference "MenuItem.count" do
      post menu_category_menu_items_path(@category), params: {
        menu_item: {
          name: "",
          price: -100,
          availability_status: "invalid"
        }
      }
    end

    assert_response 422
  end

  test "owner can update own menu item" do
    sign_in @owner

    patch menu_category_menu_item_path(@category, @menu_item),
      params: {
        menu_item: {
          name: "Spicy Chicken Burger",
          price: 550,
          availability_status: "unavailable"
        }
      }

    assert_redirected_to menu_category_menu_items_path(@category)

    @menu_item.reload

    assert_equal "Spicy Chicken Burger", @menu_item.name
    assert_equal 550, @menu_item.price
    assert_equal "unavailable", @menu_item.availability_status
  end

  test "owner cannot create item in foreign category" do
    sign_in @owner

    assert_no_difference "MenuItem.count" do
      post menu_category_menu_items_path(@other_category),
        params: {
          menu_item: {
            name: "Unauthorized Item",
            price: 100,
            availability_status: "available"
          }
        }
    end

    assert_response :not_found
  end

  test "owner cannot update foreign menu item" do
    sign_in @owner

    original_attributes = @other_item.attributes.dup

    patch menu_category_menu_item_path(@other_category, @other_item),
      params: {
        menu_item: {
          name: "Unauthorized Update"
        }
      }

    assert_response :not_found
    assert_equal original_attributes, @other_item.reload.attributes
  end

  test "owner cannot delete foreign menu item" do
    sign_in @owner

    assert_no_difference "MenuItem.count" do
      delete menu_category_menu_item_path(@other_category, @other_item)
    end

    assert_response :not_found
    assert MenuItem.exists?(@other_item.id)
  end

  test "owner can delete unprotected menu item" do
    sign_in @owner

    assert_difference "MenuItem.count", -1 do
      delete menu_category_menu_item_path(@category, @unprotected_item)
    end

    assert_response :see_other
    assert_not MenuItem.exists?(@unprotected_item.id)
  end

  test "owner cannot delete menu item referenced by order" do
    sign_in @owner

    assert_no_difference "MenuItem.count" do
      delete menu_category_menu_item_path(@category, @menu_item)
    end

    assert MenuItem.exists?(@menu_item.id)
    assert OrderItem.exists?(order_items(:order_item_a).id)
  end

  test "staff cannot create menu item" do
    sign_in @staff

    assert_no_difference "MenuItem.count" do
      post menu_category_menu_items_path(@category), params: {
        menu_item: {
          name: "Unauthorized Item",
          price: 100,
          availability_status: "available"
        }
      }
    end

    assert_response :not_found
  end

  test "staff cannot update menu item" do
    sign_in @staff

    original_attributes = @menu_item.attributes.dup

    patch menu_category_menu_item_path(@category, @menu_item),
      params: {
        menu_item: {
          name: "Unauthorized Update"
        }
      }

    assert_response :not_found
    assert_equal original_attributes, @menu_item.reload.attributes
  end

  test "staff cannot delete menu item" do
    sign_in @staff

    assert_no_difference "MenuItem.count" do
      delete menu_category_menu_item_path(@category, @unprotected_item)
    end

    assert_response :not_found
    assert MenuItem.exists?(@unprotected_item.id)
  end
end
