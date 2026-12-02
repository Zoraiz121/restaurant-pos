require "test_helper"

class OrderTest < ActiveSupport::TestCase
  setup do
    @owner = users(:owner_a)
    @restaurant = restaurants(:restaurant_a)
    @menu_item = menu_items(:chicken_burger)
    @foreign_item = menu_items(:cheese_pizza)
    @unavailable_item = menu_items(:unprotected_item)
  end

  test "creates an order with a single item" do
    order = build_order

    assert_difference("Order.count", 1) do
      assert_difference("OrderItem.count", 1) do
        order.create_with_items!([
          item_params(@menu_item, 2)
        ])
      end
    end

    assert order.persisted?
    assert_equal 1000, order.reload.total_amount
    assert_equal 1, order.order_items.count
  end

  test "creates multiple items and calculates total amount" do
    second_item = @unavailable_item
    second_item.update!(availability_status: "available")

    order = build_order

    assert_difference("Order.count", 1) do
      assert_difference("OrderItem.count", 2) do
        order.create_with_items!([
          item_params(@menu_item, 2),
          item_params(second_item, 3)
        ])
      end
    end

    assert_equal 3100, order.reload.total_amount
    assert_equal 3100, order.order_items.sum(:line_total)
  end

  test "sets initial order status to pending" do
    order = build_order
    order.status = "completed"

    order.create_with_items!([
      item_params(@menu_item, 1)
    ])

    assert_equal "pending", order.reload.status
  end

  test "assigns correct restaurant and user" do
    order = build_order.create_with_items!([
      item_params(@menu_item, 1)
    ])

    assert_equal @restaurant.id, order.reload.restaurant_id
    assert_equal @owner.id, order.user_id
  end

  test "preserves historical item name and price" do
    order = build_order.create_with_items!([
      item_params(@menu_item, 2)
    ])

    @menu_item.update!(
      name: "Updated Burger",
      price: 600
    )

    order_item = order.order_items.first.reload

    assert_equal "Chicken Burger", order_item.item_name
    assert_equal 500, order_item.unit_price
    assert_equal 2, order_item.quantity
    assert_equal 1000, order_item.line_total
    assert_equal 1000, order.reload.total_amount
  end

  test "rejects an empty order" do
    assert_order_rejected([])
  end

  [ 0, -1, 1.5, "abc", "", nil, 2_147_483_648 ].each do |quantity|
    test "rejects invalid quantity #{quantity.inspect}" do
      assert_order_rejected([
        item_params(@menu_item, quantity)
      ])
    end
  end

  test "rejects unavailable menu items" do
    assert_order_rejected([
      item_params(@unavailable_item, 1)
    ])
  end

  test "rejects temporarily unavailable menu items" do
    @menu_item.update!(
      availability_status: "temporarily_unavailable"
    )

    assert_order_rejected([
      item_params(@menu_item, 1)
    ])
  end

  test "rejects menu items from another restaurant" do
    assert_order_rejected([
      item_params(@foreign_item, 1)
    ])
  end

  test "rejects nonexistent menu items" do
    assert_order_rejected([
      {
        menu_item_id: MenuItem.maximum(:id) + 1,
        quantity: 1
      }
    ])
  end

  test "does not persist partial orders when an item is invalid" do
    assert_order_rejected([
      item_params(@menu_item, 2),
      item_params(@foreign_item, 1)
    ])
  end

  test "rejects order amounts exceeding database limits" do
    assert_order_rejected([
      item_params(@menu_item, 1_000_000)
    ])
  end

  test "prevents recreation of an existing order" do
    order = orders(:order_a)

    assert_no_difference("Order.count") do
      assert_no_difference("OrderItem.count") do
        assert_raises(ActiveRecord::RecordInvalid) do
          order.create_with_items!([
            item_params(@menu_item, 1)
          ])
        end
      end
    end
  end

  test "rejects a user belonging to another restaurant" do
    order = restaurants(:restaurant_b).orders.build(
      user: @owner
    )

    assert_no_difference("Order.count") do
      assert_no_difference("OrderItem.count") do
        assert_raises(ActiveRecord::RecordInvalid) do
          order.create_with_items!([
            item_params(@foreign_item, 1)
          ])
        end
      end
    end
  end

  private

  def build_order
    @restaurant.orders.build(user: @owner)
  end

  def item_params(menu_item, quantity)
    {
      menu_item_id: menu_item.id,
      quantity: quantity
    }
  end

  def assert_order_rejected(items)
    assert_no_difference("Order.count") do
      assert_no_difference("OrderItem.count") do
        assert_raises(ActiveRecord::RecordInvalid) do
          build_order.create_with_items!(items)
        end
      end
    end
  end
end
