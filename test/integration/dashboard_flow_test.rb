require "test_helper"

class DashboardFlowTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers

  setup do
    @owner = users(:owner_a)
    @staff = users(:staff_a)
    @own_order = orders(:order_a)
    @foreign_order = restaurants(:restaurant_b).orders.create!(
      user: users(:owner_b),
      status: "pending",
      total_amount: 750.00
    )
  end

  test "owner dashboard renders metrics, sidebar navigation, and recent orders" do
    sign_in @owner

    get dashboard_path

    assert_response :success
    assert_includes response.body, "Open Kitchen Queue"
    assert_includes response.body, "Today's Revenue"
    assert_includes response.body, "Recent Orders"
    assert_select "th", text: "Date & Time"
    assert_includes response.body, "Today,"
    assert_select "a[href=?]", staff_index_path, text: "Manage Staff"
    assert_select "a[href=?]", menu_categories_path, text: "Manage Menu"
    assert_select "a[href=?]", orders_path, text: "Manage Orders"
    assert_select "a[href=?]", reports_path, text: "View Reports", count: 1
    assert_select "a[href=?]", order_path(@own_order)
    assert_select "a[href=?]", order_path(@foreign_order), count: 0
  end

  test "staff dashboard hides restricted metrics and admin navigation" do
    sign_in @staff

    get dashboard_path

    assert_response :success
    refute_includes response.body, "Today's Revenue"
    assert_includes response.body, "Ready to Serve"
    assert_select "a[href=?]", staff_index_path, count: 0
    assert_select "a[href=?]", menu_categories_path, count: 0
    assert_select "a[href=?]", reports_path, count: 0
    assert_select "a[href=?]", orders_path, text: "Manage Orders"
  end
end
