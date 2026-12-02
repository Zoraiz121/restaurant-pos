require "test_helper"

class OrderPolicyTest < ActiveSupport::TestCase
  setup do
    @owner = users(:owner_a)
    @manager = users(:manager_a)
    @staff = users(:staff_a)
    @foreign_owner = users(:owner_b)

    @order = orders(:order_a)

    @new_order = restaurants(:restaurant_a).orders.build(
      user: @owner
    )

    @foreign_order = restaurants(:restaurant_b).orders.create!(
      user: @foreign_owner,
      status: "pending",
      total_amount: 0
    )
  end

  test "owner can access and manage restaurant orders" do
    assert_order_permissions(@owner)
  end

  test "manager can access and manage restaurant orders" do
    assert_order_permissions(@manager)
  end

  test "staff can access and manage restaurant orders" do
    assert_order_permissions(@staff)
  end

  test "foreign restaurant user cannot access another restaurant order" do
    policy = OrderPolicy.new(@foreign_owner, @order)

    refute policy.show?
    refute policy.update_status?
  end

  test "foreign restaurant user cannot create order for another restaurant" do
    policy = OrderPolicy.new(@foreign_owner, @new_order)

    refute policy.new?
    refute policy.create?
  end

  test "user without order creation permission cannot access orders" do
    @staff.role.role_permissions
      .find_by!(permission: permissions(:create_orders))
      .destroy!

    refute OrderPolicy.new(@staff, Order).index?
    refute OrderPolicy.new(@staff, @order).show?
    refute OrderPolicy.new(@staff, @new_order).new?
    refute OrderPolicy.new(@staff, @new_order).create?
  end

  test "user without status permission cannot update order status" do
    @staff.role.role_permissions
      .find_by!(permission: permissions(:update_order_status))
      .destroy!

    refute OrderPolicy.new(@staff, @order).update_status?
  end

  test "owner scope returns only own restaurant orders" do
    assert_restaurant_scope(@owner)
  end

  test "manager scope returns only own restaurant orders" do
    assert_restaurant_scope(@manager)
  end

  test "staff scope returns only own restaurant orders" do
    assert_restaurant_scope(@staff)
  end

  test "foreign owner scope excludes other restaurant orders" do
    scope = OrderPolicy::Scope.new(
      @foreign_owner, Order
    ).resolve

    assert_includes scope, @foreign_order
    refute_includes scope, @order
  end

  test "scope returns no orders without creation permission" do
    @staff.role.role_permissions
      .find_by!(permission: permissions(:create_orders))
      .destroy!

    scope = OrderPolicy::Scope.new(@staff, Order).resolve

    assert_empty scope
  end

  test "guest cannot initialize order policy" do
    assert_raises(Pundit::NotAuthorizedError) do
      OrderPolicy.new(nil, @order)
    end
  end

  test "guest cannot initialize order policy scope" do
    assert_raises(Pundit::NotAuthorizedError) do
      OrderPolicy::Scope.new(nil, Order)
    end
  end

  test "generic order update is not permitted" do
    [ @owner, @manager, @staff ].each do |user|
      policy = OrderPolicy.new(user, @order)

      refute policy.edit?
      refute policy.update?
    end
  end

  test "order deletion is not permitted" do
    [ @owner, @manager, @staff ].each do |user|
      refute OrderPolicy.new(user, @order).destroy?
    end
  end

  private

  def assert_order_permissions(user)
    assert OrderPolicy.new(user, Order).index?

    assert OrderPolicy.new(user, @order).show?
    assert OrderPolicy.new(user, @order).update_status?

    assert OrderPolicy.new(user, @new_order).new?
    assert OrderPolicy.new(user, @new_order).create?
  end

  def assert_restaurant_scope(user)
    scope = OrderPolicy::Scope.new(user, Order).resolve

    assert_includes scope, @order
    refute_includes scope, @foreign_order

    assert scope.all? { |order| order.restaurant_id == user.restaurant_id }
  end
end
