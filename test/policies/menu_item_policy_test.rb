require "test_helper"

class MenuItemPolicyTest < ActiveSupport::TestCase
  setup do
    @owner = users(:owner_a)
    @manager = users(:manager_a)
    @staff = users(:staff_a)
    @other_owner = users(:owner_b)

    @menu_item = menu_items(:chicken_burger)
    @other_item = menu_items(:cheese_pizza)
  end

  test "owner can manage own restaurant menu items" do
    policy = MenuItemPolicy.new(@owner, @menu_item)

    %i[index? show? new? create? edit? update? destroy?].each do |action|
      assert policy.public_send(action),
        "Owner should be allowed to perform #{action}"
    end
  end

  test "manager can manage own restaurant menu items" do
    policy = MenuItemPolicy.new(@manager, @menu_item)

    %i[index? show? new? create? edit? update? destroy?].each do |action|
      assert policy.public_send(action),
        "Manager should be allowed to perform #{action}"
    end
  end

  test "staff cannot manage menu items" do
    policy = MenuItemPolicy.new(@staff, @menu_item)

    %i[index? show? new? create? edit? update? destroy?].each do |action|
      assert_not policy.public_send(action),
        "Staff should not be allowed to perform #{action}"
    end
  end

  test "owner cannot access another restaurant menu item" do
    policy = MenuItemPolicy.new(@owner, @other_item)

    %i[show? new? create? edit? update? destroy?].each do |action|
      assert_not policy.public_send(action),
        "Cross-restaurant #{action} should be denied"
    end
  end

  test "manager cannot access another restaurant menu item" do
    policy = MenuItemPolicy.new(@manager, @other_item)

    %i[show? new? create? edit? update? destroy?].each do |action|
      assert_not policy.public_send(action)
    end
  end

  test "owner scope returns only own restaurant menu items" do
    scope = MenuItemPolicy::Scope.new(
      @owner, MenuItem
    ).resolve

    assert_equal [
      menu_items(:chicken_burger).id,
      menu_items(:unprotected_item).id
    ].sort, scope.pluck(:id).sort
  end

  test "manager scope returns only own restaurant menu items" do
    scope = MenuItemPolicy::Scope.new(
      @manager, MenuItem
    ).resolve

    assert_equal [
      menu_items(:chicken_burger).id,
      menu_items(:unprotected_item).id
    ].sort, scope.pluck(:id).sort
  end

  test "staff scope returns no menu items" do
    scope = MenuItemPolicy::Scope.new(
      @staff, MenuItem
    ).resolve

    assert_empty scope
  end

  test "second restaurant owner scope is isolated" do
    scope = MenuItemPolicy::Scope.new(
      @other_owner, MenuItem
    ).resolve

    assert_equal [ @other_item.id ], scope.pluck(:id)
  end

  test "guest cannot initialize menu item policy" do
    assert_raises Pundit::NotAuthorizedError do
      MenuItemPolicy.new(nil, @menu_item)
    end
  end

  test "guest cannot initialize menu item scope" do
    assert_raises Pundit::NotAuthorizedError do
      MenuItemPolicy::Scope.new(nil, MenuItem)
    end
  end
end
