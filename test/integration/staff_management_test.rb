require "test_helper"

class StaffManagementTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers

  setup do
    @owner = users(:owner_a)
    @manager = users(:manager_a)
    @staff = users(:staff_a)
    @foreign_owner = users(:owner_b)

    @owner_role = roles(:owner)
    @manager_role = roles(:manager)
    @staff_role = roles(:staff)

    @order = orders(:order_a)
    @payment = payments(:payment_a)

    @password = "Password123!"
  end

  # ==========================================
  # ROLE MANAGEMENT
  # ==========================================

  test "owner can access staff management page" do
    sign_in @owner

    get edit_staff_path(@staff)

    assert_response :success
    assert_includes response.body, @staff.name
    assert_select "form[action=?]", staff_path(@staff)
  end

  test "owner can promote staff to manager" do
    sign_in @owner

    patch staff_path(@staff), params: {
      user: { role_id: @manager_role.id }
    }

    assert_response :see_other
    assert_redirected_to staff_index_path
    assert_equal @manager_role.id, @staff.reload.role_id
  end

  test "promoted staff gains manager permissions" do
    refute @staff.has_permission?(:manage_menu)

    sign_in @owner

    patch staff_path(@staff), params: {
      user: { role_id: @manager_role.id }
    }

    assert_response :see_other
    assert @staff.reload.has_permission?(:manage_menu)
    refute @staff.has_permission?(:manage_staff)

    sign_out @owner
    sign_in @staff

    get menu_categories_path

    assert_response :success
  end

  test "owner can demote manager to staff" do
    sign_in @owner

    patch staff_path(@manager), params: {
      user: { role_id: @staff_role.id }
    }

    assert_response :see_other
    assert_redirected_to staff_index_path
    assert_equal @staff_role.id, @manager.reload.role_id
  end

  test "demoted manager loses manager permissions" do
    assert @manager.has_permission?(:manage_menu)

    sign_in @owner

    patch staff_path(@manager), params: {
      user: { role_id: @staff_role.id }
    }

    assert_response :see_other
    refute @manager.reload.has_permission?(:manage_menu)
    assert @manager.has_permission?(:create_orders)

    sign_out @owner
    sign_in @manager

    get menu_categories_path

    assert_response :forbidden
  end

  test "owner cannot assign owner role to staff" do
    sign_in @owner

    patch staff_path(@staff), params: {
      user: { role_id: @owner_role.id }
    }

    assert_response :unprocessable_entity
    assert_equal @staff_role.id, @staff.reload.role_id
  end

  # ==========================================
  # AUTHORIZATION
  # ==========================================

  test "manager cannot change staff role" do
    sign_in @manager

    patch staff_path(@staff), params: {
      user: { role_id: @manager_role.id }
    }

    assert_response :forbidden
    assert_equal @staff_role.id, @staff.reload.role_id
  end

  test "staff cannot change their own role" do
    sign_in @staff

    patch staff_path(@staff), params: {
      user: { role_id: @manager_role.id }
    }

    assert_response :forbidden
    assert_equal @staff_role.id, @staff.reload.role_id
  end

  test "owner cannot modify their own role" do
    sign_in @owner

    patch staff_path(@owner), params: {
      user: { role_id: @staff_role.id }
    }

    assert_response :forbidden
    assert_equal @owner_role.id, @owner.reload.role_id
  end

  test "owner cannot access their own staff edit page" do
    sign_in @owner

    get edit_staff_path(@owner)

    assert_response :forbidden
  end

  # ==========================================
  # TENANT ISOLATION
  # ==========================================

  test "foreign owner cannot access staff edit page" do
    sign_in @foreign_owner

    get edit_staff_path(@staff)

    assert_response :not_found
  end

  test "foreign owner cannot change staff role" do
    sign_in @foreign_owner

    patch staff_path(@staff), params: {
      user: { role_id: @manager_role.id }
    }

    assert_response :not_found
    assert_equal @staff_role.id, @staff.reload.role_id
  end

  # ==========================================
  # ACCOUNT MANAGEMENT
  # ==========================================

  test "owner can deactivate staff account" do
    sign_in @owner

    assert @staff.active?

    assert_no_difference("User.count") do
      patch deactivate_staff_path(@staff)
    end

    assert_response :see_other
    assert_redirected_to staff_index_path
    refute @staff.reload.active?
    assert_equal @staff_role.id, @staff.role_id
  end

  test "owner can reactivate staff account" do
    @staff.update!(active: false)

    sign_in @owner

    patch reactivate_staff_path(@staff)

    assert_response :see_other
    assert_redirected_to staff_index_path
    assert @staff.reload.active?
    assert_equal @staff_role.id, @staff.role_id
  end

  test "owner cannot deactivate their own account" do
    sign_in @owner

    patch deactivate_staff_path(@owner)

    assert_response :forbidden
    assert @owner.reload.active?
  end

  test "manager cannot deactivate staff account" do
    sign_in @manager

    patch deactivate_staff_path(@staff)

    assert_response :forbidden
    assert @staff.reload.active?
  end

  test "staff cannot deactivate another account" do
    sign_in @staff

    patch deactivate_staff_path(@manager)

    assert_response :forbidden
    assert @manager.reload.active?
  end

  test "manager cannot reactivate staff account" do
    @staff.update!(active: false)

    sign_in @manager

    patch reactivate_staff_path(@staff)

    assert_response :forbidden
    refute @staff.reload.active?
  end

  test "foreign owner cannot deactivate staff account" do
    sign_in @foreign_owner

    patch deactivate_staff_path(@staff)

    assert_response :not_found
    assert @staff.reload.active?
  end

  test "foreign owner cannot reactivate staff account" do
    @staff.update!(active: false)

    sign_in @foreign_owner

    patch reactivate_staff_path(@staff)

    assert_response :not_found
    refute @staff.reload.active?
  end

  # ==========================================
  # HISTORICAL DATA PRESERVATION
  # ==========================================

  test "deactivating staff preserves orders and payments" do
    @order.update!(user: @staff)
    @payment.update!(user: @staff)

    sign_in @owner

    assert_no_difference("User.count") do
      assert_no_difference("Order.count") do
        assert_no_difference("Payment.count") do
          patch deactivate_staff_path(@staff)
        end
      end
    end

    assert_response :see_other
    refute @staff.reload.active?

    assert_equal @staff.id, @order.reload.user_id
    assert_equal @staff.id, @payment.reload.user_id
  end

  # ==========================================
  # AUTHENTICATION
  # ==========================================

  test "active staff can log in" do
    post user_session_path, params: {
      user: {
        email: @staff.email,
        password: @password
      }
    }

    get orders_path

    assert_response :success
  end

  test "inactive staff cannot log in" do
    @staff.update!(active: false)

    post user_session_path, params: {
      user: {
        email: @staff.email,
        password: @password
      }
    }

    get orders_path

    assert_response :see_other
    assert_redirected_to new_user_session_path
  end

  test "inactive staff receives deactivation message" do
    @staff.update!(active: false)

    post user_session_path, params: {
      user: {
        email: @staff.email,
        password: @password
      }
    }

    if response.redirect?
      follow_redirect!
    end

    assert_includes response.body,
                    "Your account has been deactivated."
  end

  test "existing staff session loses access after deactivation" do
    staff_session = open_session
    owner_session = open_session

    staff_session.post user_session_path, params: {
      user: {
        email: @staff.email,
        password: @password
      }
    }

    staff_session.get orders_path
    assert_equal 200, staff_session.response.status

    owner_session.post user_session_path, params: {
      user: {
        email: @owner.email,
        password: @password
      }
    }

    owner_session.patch deactivate_staff_path(@staff)

    assert_equal 303, owner_session.response.status
    refute @staff.reload.active?

    staff_session.get orders_path

    assert_equal 303, staff_session.response.status

    assert_equal new_user_session_url(
      host: staff_session.request.host
    ), staff_session.response.location
  end

  test "reactivated staff can log in again" do
    @staff.update!(active: false)

    sign_in @owner

    patch reactivate_staff_path(@staff)

    assert_response :see_other
    assert @staff.reload.active?

    sign_out @owner

    post user_session_path, params: {
      user: {
        email: @staff.email,
        password: @password
      }
    }

    get orders_path

    assert_response :success
  end

  # ==========================================
  # GUEST ACCESS
  # ==========================================

  test "guest cannot change staff role" do
    patch staff_path(@staff), params: {
      user: { role_id: @manager_role.id }
    }

    assert_response :see_other
    assert_redirected_to new_user_session_path
    assert_equal @staff_role.id, @staff.reload.role_id
  end

  test "guest cannot deactivate staff account" do
    patch deactivate_staff_path(@staff)

    assert_response :see_other
    assert_redirected_to new_user_session_path
    assert @staff.reload.active?
  end

  test "guest cannot reactivate staff account" do
    @staff.update!(active: false)

    patch reactivate_staff_path(@staff)

    assert_response :see_other
    assert_redirected_to new_user_session_path
    refute @staff.reload.active?
  end

  # ==========================================
  # PARAMETER TAMPERING
  # ==========================================

  test "role update ignores protected user attributes" do
    sign_in @owner

    original_name = @staff.name
    original_email = @staff.email
    original_restaurant_id = @staff.restaurant_id

    patch staff_path(@staff), params: {
      user: {
        role_id: @manager_role.id,
        restaurant_id: @foreign_owner.restaurant_id,
        active: false,
        name: "Modified Name",
        email: "modified@example.com"
      }
    }

    assert_response :see_other

    @staff.reload

    assert_equal @manager_role.id, @staff.role_id
    assert_equal original_restaurant_id, @staff.restaurant_id
    assert_equal original_name, @staff.name
    assert_equal original_email, @staff.email
    assert @staff.active?
  end

  # ==========================================
  # USER INTERFACE
  # ==========================================

  test "staff listing displays management links and protects owner" do
    sign_in @owner

    get staff_index_path

    assert_response :success

    assert_select "a[href=?]", edit_staff_path(@staff),
                  count: 1

    assert_select "a[href=?]", edit_staff_path(@manager),
                  count: 1

    assert_select "a[href=?]", edit_staff_path(@owner),
                  count: 0

    assert_select "a[href=?]", edit_staff_path(@foreign_owner),
                  count: 0
  end

  test "staff edit page displays deactivate action for active account" do
    sign_in @owner

    get edit_staff_path(@staff)

    assert_response :success

    assert_select "form[action=?]",
                  deactivate_staff_path(@staff),
                  count: 1

    assert_select "form[action=?]",
                  reactivate_staff_path(@staff),
                  count: 0
  end

  test "staff edit page displays reactivate action for inactive account" do
    @staff.update!(active: false)

    sign_in @owner

    get edit_staff_path(@staff)

    assert_response :success

    assert_select "form[action=?]",
                  reactivate_staff_path(@staff),
                  count: 1

    assert_select "form[action=?]",
                  deactivate_staff_path(@staff),
                  count: 0
  end
end
