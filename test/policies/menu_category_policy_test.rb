require "test_helper"

class MenuCategoryPolicyTest < ActiveSupport::TestCase
  setup do
    @owner = users(:owner_a)
    @manager = users(:manager_a)
    @staff = users(:staff_a)
    @other_owner = users(:owner_b)

    @category = menu_categories(:burgers)
    @other_category = menu_categories(:pizza)
  end

  test "owner can manage own restaurant categories" do
    policy = MenuCategoryPolicy.new(@owner, @category)

    %i[index? show? new? create? edit? update? destroy?].each do |action|
      assert policy.public_send(action),
        "Owner should be allowed to perform #{action}"
    end
  end

  test "manager can manage own restaurant categories" do
    policy = MenuCategoryPolicy.new(@manager, @category)

    %i[index? show? new? create? edit? update? destroy?].each do |action|
      assert policy.public_send(action),
        "Manager should be allowed to perform #{action}"
    end
  end

  test "staff cannot manage categories" do
    policy = MenuCategoryPolicy.new(@staff, @category)

    %i[index? show? new? create? edit? update? destroy?].each do |action|
      assert_not policy.public_send(action),
        "Staff should not be allowed to perform #{action}"
    end
  end

  test "owner cannot access another restaurant category" do
    policy = MenuCategoryPolicy.new(@owner, @other_category)

    %i[show? new? create? edit? update? destroy?].each do |action|
      assert_not policy.public_send(action),
        "Cross-restaurant #{action} should be denied"
    end
  end

  test "manager cannot access another restaurant category" do
    policy = MenuCategoryPolicy.new(@manager, @other_category)

    %i[show? new? create? edit? update? destroy?].each do |action|
      assert_not policy.public_send(action)
    end
  end

  test "owner scope returns only own restaurant categories" do
    scope = MenuCategoryPolicy::Scope.new(
      @owner, MenuCategory
    ).resolve

    assert_equal [
      menu_categories(:burgers).id,
      menu_categories(:empty_category).id
    ].sort, scope.pluck(:id).sort
  end

  test "manager scope returns only own restaurant categories" do
    scope = MenuCategoryPolicy::Scope.new(
      @manager, MenuCategory
    ).resolve

    assert_equal [
      menu_categories(:burgers).id,
      menu_categories(:empty_category).id
    ].sort, scope.pluck(:id).sort
  end

  test "staff scope returns no categories" do
    scope = MenuCategoryPolicy::Scope.new(
      @staff, MenuCategory
    ).resolve

    assert_empty scope
  end

  test "second restaurant owner scope is isolated" do
    scope = MenuCategoryPolicy::Scope.new(
      @other_owner, MenuCategory
    ).resolve

    assert_equal [ @other_category.id ], scope.pluck(:id)
  end

  test "guest cannot initialize category policy" do
    assert_raises Pundit::NotAuthorizedError do
      MenuCategoryPolicy.new(nil, @category)
    end
  end

  test "guest cannot initialize category scope" do
    assert_raises Pundit::NotAuthorizedError do
      MenuCategoryPolicy::Scope.new(nil, MenuCategory)
    end
  end
end
