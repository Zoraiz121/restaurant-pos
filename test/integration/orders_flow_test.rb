require "test_helper"

class OrdersFlowTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers

  setup do
    @owner = users(:owner_a)
    @manager = users(:manager_a)
    @staff = users(:staff_a)
    @foreign_owner = users(:owner_b)

    @restaurant = restaurants(:restaurant_a)
    @menu_item = menu_items(:chicken_burger)
    @unavailable_item = menu_items(:unprotected_item)
    @foreign_item = menu_items(:cheese_pizza)

    @order = orders(:order_a)
  end

  test "owner can access order listing" do
    sign_in @owner

    get orders_path

    assert_response :success
  end

  test "manager can access order listing" do
    sign_in @manager

    get orders_path

    assert_response :success
  end

  test "staff can access order listing" do
    sign_in @staff

    get orders_path

    assert_response :success
  end

  test "owner can access order creation form" do
    sign_in @owner

    get new_order_path

    assert_response :success
    assert_select "form[action=?]", orders_path
  end

  test "creation form displays restaurant menu items and disables unavailable items" do
    sign_in @owner

    get new_order_path

    assert_response :success

    # Available and unavailable restaurant items are visible.
    assert_includes response.body, @menu_item.name
    assert_includes response.body, @unavailable_item.name

    # Other restaurants' menu items remain hidden.
    refute_includes response.body, @foreign_item.name

    # Availability status column is displayed.
    assert_select "th", text: "Availability Status"

    # Available item quantity input is enabled.
    assert_select "input#quantity_#{@menu_item.id}:not([disabled])",
                  count: 1

    # Unavailable item quantity input is disabled.
    assert_select "input#quantity_#{@unavailable_item.id}[disabled]",
                  count: 1

    # Available item can be submitted.
    assert_select "input[type='hidden'][name='order[items][][menu_item_id]'][value='#{@menu_item.id}']",
                  count: 1

    # Unavailable item is excluded from order submission fields.
    assert_select "input[type='hidden'][name='order[items][][menu_item_id]'][value='#{@unavailable_item.id}']",
                  count: 0
  end

  test "creation form disables temporarily unavailable menu items" do
    @menu_item.update!(
      availability_status: "temporarily_unavailable"
    )

    sign_in @owner

    get new_order_path

    assert_response :success

    # Temporarily unavailable item remains visible.
    assert_includes response.body, @menu_item.name

    # Availability status is displayed.
    assert_includes response.body, "Temporarily unavailable"

    # Quantity input is disabled.
    assert_select "input#quantity_#{@menu_item.id}[disabled]",
                  count: 1

    # Item is excluded from order submission fields.
    assert_select "input[type='hidden'][name='order[items][][menu_item_id]'][value='#{@menu_item.id}']",
                  count: 0
  end

  test "owner can create an order" do
    sign_in @owner

    assert_difference("Order.count", 1) do
      assert_difference("OrderItem.count", 1) do
        post orders_path, params: valid_order_params
      end
    end

    order = Order.find_by!(notes: "Integration test order")

    assert_response :see_other
    assert_redirected_to order_path(order)

    assert_equal @owner.id, order.user_id
    assert_equal @restaurant.id, order.restaurant_id
    assert_equal "pending", order.status
    assert_equal 1000, order.total_amount
  end

  test "staff can create orders without menu management permission" do
    sign_in @staff

    refute @staff.has_permission?(:manage_menu)

    assert_difference("Order.count", 1) do
      post orders_path, params: valid_order_params
    end

    order = Order.find_by!(notes: "Integration test order")

    assert_redirected_to order_path(order)
    assert_equal @staff.id, order.user_id
  end

  test "owner can view restaurant order details" do
    sign_in @owner

    get order_path(@order)

    assert_response :success
    assert_includes response.body, "Chicken Burger"
    assert_includes response.body, "Pending"
  end

  test "creates multiple order items with correct total" do
    sign_in @owner

    @unavailable_item.update!(
      availability_status: "available"
    )

    params = valid_order_params

    params[:order][:items] << {
      menu_item_id: @unavailable_item.id,
      quantity: 3
    }

    assert_difference("Order.count", 1) do
      assert_difference("OrderItem.count", 2) do
        post orders_path, params: params
      end
    end

    order = Order.find_by!(notes: "Integration test order")

    assert_redirected_to order_path(order)
    assert_equal 3100, order.total_amount
  end

  test "rejects empty order submission" do
    sign_in @owner

    assert_order_rejected([])
  end

  test "rejects order containing only zero quantity" do
    sign_in @owner

    assert_order_rejected([
      { menu_item_id: @menu_item.id, quantity: 0 }
    ])
  end

  test "rejects negative quantity" do
    sign_in @owner

    assert_order_rejected([
      { menu_item_id: @menu_item.id, quantity: -1 }
    ])
  end

  test "rejects unavailable menu item" do
    sign_in @owner

    assert_order_rejected([
      { menu_item_id: @unavailable_item.id, quantity: 1 }
    ])
  end

  test "rejects temporarily unavailable menu item" do
    @menu_item.update!(
      availability_status: "temporarily_unavailable"
    )

    sign_in @owner

    assert_order_rejected([
      { menu_item_id: @menu_item.id, quantity: 1 }
    ])
  end

  test "rejects menu item belonging to another restaurant" do
    sign_in @owner

    assert_order_rejected([
      { menu_item_id: @foreign_item.id, quantity: 1 }
    ])
  end

  test "cannot access another restaurant order" do
    sign_in @foreign_owner

    get order_path(@order)

    assert_response :not_found
  end

  test "order listing excludes foreign restaurant orders" do
    sign_in @foreign_owner

    get orders_path

    assert_response :success
    assert_select "a[href=?]", order_path(@order), count: 0
  end

  test "ignores tampered order attributes and item prices" do
    sign_in @owner

    params = valid_order_params

    params[:order].merge!(
      restaurant_id: @foreign_owner.restaurant_id,
      user_id: @foreign_owner.id,
      status: "completed",
      total_amount: 1
    )

    params[:order][:items].first.merge!(
      item_name: "Fake item",
      unit_price: 1,
      line_total: 2
    )

    assert_difference("Order.count", 1) do
      post orders_path, params: params
    end

    order = Order.find_by!(notes: "Integration test order")
    order_item = order.order_items.first

    assert_redirected_to order_path(order)

    assert_equal @restaurant.id, order.restaurant_id
    assert_equal @owner.id, order.user_id
    assert_equal "pending", order.status
    assert_equal 1000, order.total_amount

    assert_equal @menu_item.name, order_item.item_name
    assert_equal 500, order_item.unit_price
    assert_equal 1000, order_item.line_total
  end

  test "user without permission cannot list orders" do
    remove_order_permission

    sign_in @staff

    get orders_path

    assert_response :forbidden
  end

  test "user without permission cannot access creation form" do
    remove_order_permission

    sign_in @staff

    get new_order_path

    assert_response :forbidden
  end

  test "user without permission cannot create orders" do
    remove_order_permission

    sign_in @staff

    assert_no_difference("Order.count") do
      assert_no_difference("OrderItem.count") do
        post orders_path, params: valid_order_params
      end
    end

    assert_response :forbidden
  end

  test "guest cannot access order listing" do
    get orders_path

    assert_response :see_other
    assert_redirected_to new_user_session_path
  end

  test "guest cannot access creation form" do
    get new_order_path

    assert_response :see_other
    assert_redirected_to new_user_session_path
  end

  test "guest cannot create orders" do
    assert_no_difference("Order.count") do
      assert_no_difference("OrderItem.count") do
        post orders_path, params: valid_order_params
      end
    end

    assert_response :see_other
    assert_redirected_to new_user_session_path
  end

  test "guest cannot view order details" do
    get order_path(@order)

    assert_response :see_other
    assert_redirected_to new_user_session_path
  end

  test "dashboard displays order management navigation" do
    sign_in @owner

    get dashboard_path

    assert_response :success
    assert_select "a[href=?]", orders_path,
                  text: "Manage Orders"
  end

  private

  def valid_order_params
    {
      order: {
        notes: "Integration test order",
        items: [
          {
            menu_item_id: @menu_item.id,
            quantity: 2
          }
        ]
      }
    }
  end

  def assert_order_rejected(items)
    assert_no_difference("Order.count") do
      assert_no_difference("OrderItem.count") do
        post orders_path, params: {
          order: {
            notes: "Invalid order",
            items: items
          }
        }
      end
    end

    assert_response :unprocessable_entity
  end

  def remove_order_permission
    @staff.role.role_permissions
      .find_by!(permission: permissions(:create_orders))
      .destroy!
  end
end
