require "test_helper"

class MenuCategoriesTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers

  setup do
    @owner = users(:owner_a)
    @manager = users(:manager_a)
    @staff = users(:staff_a)

    @category = menu_categories(:burgers)
    @other_category = menu_categories(:pizza)
    @empty_category = menu_categories(:empty_category)
  end

  test "guest is redirected to login" do
    get menu_categories_path

    assert_response :see_other
    assert_redirected_to new_user_session_path
  end

  test "owner can access category index" do
    sign_in @owner

    get menu_categories_path

    assert_response :success
  end

  test "manager can access category index" do
    sign_in @manager

    get menu_categories_path

    assert_response :success
  end

  test "staff cannot access category index" do
    sign_in @staff

    get menu_categories_path

    assert_response :forbidden
  end

  test "owner can view own category" do
    sign_in @owner

    get menu_category_path(@category)

    assert_response :success
  end

  test "owner cannot view foreign category" do
    sign_in @owner

    get menu_category_path(@other_category)

    assert_response :not_found
  end

  test "owner can create category" do
    sign_in @owner

    assert_difference "MenuCategory.count", 1 do
      post menu_categories_path, params: {
        menu_category: {
          name: "Drinks",
          description: "Cold beverages"
        }
      }
    end

    category = MenuCategory.find_by!(
      restaurant: @owner.restaurant,
      name: "Drinks"
    )

    assert_equal @owner.restaurant_id, category.restaurant_id
    assert_response :redirect
  end

  test "owner cannot create invalid category" do
    sign_in @owner

    assert_no_difference "MenuCategory.count" do
      post menu_categories_path, params: {
        menu_category: {
          name: ""
        }
      }
    end

    assert_response 422
  end

  test "owner can update own category" do
    sign_in @owner

    patch menu_category_path(@category), params: {
      menu_category: {
        name: "Premium Burgers"
      }
    }

    assert_response :redirect
    assert_equal "Premium Burgers", @category.reload.name
  end

  test "owner cannot update foreign category" do
    sign_in @owner

    original_name = @other_category.name

    patch menu_category_path(@other_category), params: {
      menu_category: {
        name: "Unauthorized Update"
      }
    }

    assert_response :not_found
    assert_equal original_name, @other_category.reload.name
  end

  test "owner can delete empty category" do
    sign_in @owner

    assert_difference "MenuCategory.count", -1 do
      delete menu_category_path(@empty_category)
    end

    assert_response :redirect
    assert_not MenuCategory.exists?(@empty_category.id)
  end

  test "owner cannot delete populated category" do
    sign_in @owner

    assert_no_difference "MenuCategory.count" do
      delete menu_category_path(@category)
    end

    assert MenuCategory.exists?(@category.id)
    assert MenuItem.exists?(menu_items(:chicken_burger).id)
  end

  test "owner cannot delete foreign category" do
    sign_in @owner

    assert_no_difference "MenuCategory.count" do
      delete menu_category_path(@other_category)
    end

    assert_response :not_found
    assert MenuCategory.exists?(@other_category.id)
  end

  test "staff cannot create category" do
    sign_in @staff

    assert_no_difference "MenuCategory.count" do
      post menu_categories_path, params: {
        menu_category: {
          name: "Unauthorized Category"
        }
      }
    end

    assert_response :forbidden
  end
end
