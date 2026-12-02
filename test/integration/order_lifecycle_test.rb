require "test_helper"

class OrderLifecycleTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers

  setup do
    @owner = users(:owner_a)
    @manager = users(:manager_a)
    @staff = users(:staff_a)
    @foreign_owner = users(:owner_b)
    @order = orders(:order_a)
  end

  test "owner can move pending order to preparing" do
    sign_in @owner

    update_order_status("preparing")

    assert_response :see_other
    assert_redirected_to order_path(@order)
    assert_equal "preparing", @order.reload.status
  end

  test "owner can move preparing order to ready" do
    sign_in @owner
    @order.update!(status: "preparing")

    update_order_status("ready")

    assert_response :see_other
    assert_equal "ready", @order.reload.status
  end

  test "owner can move ready order to completed" do
    sign_in @owner
    @order.update!(status: "ready")

    update_order_status("completed")

    assert_response :see_other
    assert_equal "completed", @order.reload.status
  end

  test "owner can cancel pending order" do
    sign_in @owner

    update_order_status("cancelled")

    assert_response :see_other
    assert_equal "cancelled", @order.reload.status
  end

  test "preparing order only displays ready option" do
    sign_in @owner
    @order.update!(status: "preparing")

    get order_path(@order)

    assert_response :success

    assert_select "select[name='order[status]']" do
      assert_select "option", count: 1
      assert_select "option[value='ready']", count: 1
      assert_select "option[value='cancelled']", count: 0
    end
  end

  test "completed order does not display status update form" do
    sign_in @owner
    @order.update!(status: "completed")

    get order_path(@order)

    assert_response :success
    assert_select "select[name='order[status]']", count: 0
  end

  test "cancelled order does not display status update form" do
    sign_in @owner
    @order.update!(status: "cancelled")

    get order_path(@order)

    assert_response :success
    assert_select "select[name='order[status]']", count: 0
  end

  test "manager can update order status" do
    sign_in @manager

    update_order_status("preparing")

    assert_response :see_other
    assert_equal "preparing", @order.reload.status
  end

  test "staff can update order status" do
    sign_in @staff

    update_order_status("preparing")

    assert_response :see_other
    assert_equal "preparing", @order.reload.status
  end

  test "user without status permission cannot update order" do
    @staff.role.role_permissions.find_by!(
      permission: permissions(:update_order_status)
    ).destroy!

    sign_in @staff

    get order_path(@order)

    assert_response :success
    assert_select "select[name='order[status]']", count: 0

    update_order_status("preparing")

    assert_response :forbidden
    assert_equal "pending", @order.reload.status
  end

  test "user cannot update another restaurant order" do
    sign_in @foreign_owner

    update_order_status("preparing")

    assert_response :not_found
    assert_equal "pending", @order.reload.status
  end

  test "guest cannot update order status" do
    update_order_status("preparing")

    assert_response :see_other
    assert_redirected_to new_user_session_path
    assert_equal "pending", @order.reload.status
  end

  private

  def update_order_status(status)
    patch update_status_order_path(@order), params: {
      order: { status: status }
    }
  end
end
