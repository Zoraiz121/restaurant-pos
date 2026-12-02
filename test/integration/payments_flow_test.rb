require "test_helper"

class PaymentsFlowTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers

  setup do
    @owner = users(:owner_a)
    @manager = users(:manager_a)
    @staff = users(:staff_a)
    @foreign_owner = users(:owner_b)
    @order = orders(:order_a)

    @order.update!(status: "completed")
  end

  test "owner can record cash payment" do
    sign_in @owner

    assert_difference "Payment.count", 1 do
      record_payment("cash")
    end

    assert_response :see_other
    assert_redirected_to order_path(@order)

    payment = completed_payment

    assert_equal "cash", payment.payment_method
    assert_equal "completed", payment.status
  end

  test "owner can record card payment" do
    sign_in @owner

    assert_difference "Payment.count", 1 do
      record_payment("card")
    end

    assert_response :see_other
    assert_equal "card", completed_payment.payment_method
  end

  test "payment stores correct amount user and timestamp" do
    sign_in @owner

    record_payment("cash")

    payment = completed_payment

    assert_equal @order.total_amount, payment.amount
    assert_equal @owner.id, payment.user_id
    assert_equal @order.id, payment.order_id
    assert_not_nil payment.paid_at
    assert_equal "completed", @order.reload.status
  end

  test "cannot record payment for pending order" do
    assert_payment_rejected_for("pending")
  end

  test "cannot record payment for preparing order" do
    assert_payment_rejected_for("preparing")
  end

  test "cannot record payment for ready order" do
    assert_payment_rejected_for("ready")
  end

  test "cannot record payment for cancelled order" do
    assert_payment_rejected_for("cancelled")
  end

  test "cannot record duplicate completed payment" do
    sign_in @owner

    assert_difference "Payment.count", 1 do
      record_payment("cash")
    end

    assert_no_difference "Payment.count" do
      record_payment("card")
    end

    assert_response :see_other
    assert_equal 1,
      @order.payments.where(status: "completed").count
  end

  test "rejects invalid payment method" do
    sign_in @owner

    assert_no_difference "Payment.count" do
      record_payment("invalid")
    end

    assert_response :see_other
    assert_nil completed_payment
  end

  test "manager can record payment" do
    sign_in @manager

    assert_difference "Payment.count", 1 do
      record_payment("cash")
    end

    assert_response :see_other
    assert_equal @manager.id, completed_payment.user_id
  end

  test "staff can record payment" do
    sign_in @staff

    assert_difference "Payment.count", 1 do
      record_payment("card")
    end

    assert_response :see_other
    assert_equal @staff.id, completed_payment.user_id
  end

  test "user without payment permission cannot record payment" do
    @staff.role.role_permissions.find_by!(
      permission: permissions(:record_payments)
    ).destroy!

    sign_in @staff

    get order_path(@order)

    assert_response :success
    assert_select "select[name='payment[payment_method]']",
      count: 0

    assert_no_difference "Payment.count" do
      record_payment("cash")
    end

    assert_response :forbidden
  end

  test "user cannot record another restaurant payment" do
    sign_in @foreign_owner

    assert_no_difference "Payment.count" do
      record_payment("cash")
    end

    assert_response :not_found
  end

  test "guest cannot record payment" do
    assert_no_difference "Payment.count" do
      record_payment("cash")
    end

    assert_response :see_other
    assert_redirected_to new_user_session_path
  end

  test "payment ignores unauthorized attributes" do
    sign_in @owner

    assert_difference "Payment.count", 1 do
      post order_payments_path(@order), params: {
        payment: {
          payment_method: "cash",
          amount: 1,
          user_id: @foreign_owner.id,
          status: "failed"
        }
      }
    end

    payment = completed_payment

    assert_equal @order.total_amount, payment.amount
    assert_equal @owner.id, payment.user_id
    assert_equal "completed", payment.status
  end

  test "payment form disappears after successful payment" do
    sign_in @owner

    get order_path(@order)

    assert_response :success
    assert_select "select[name='payment[payment_method]']",
      count: 1

    record_payment("cash")

    get order_path(@order)

    assert_response :success
    assert_select "select[name='payment[payment_method]']",
      count: 0

    assert_match "Amount Paid:", response.body
    assert_match "Recorded By:", response.body
  end

  private

  def record_payment(method)
    post order_payments_path(@order), params: {
      payment: { payment_method: method }
    }
  end

  def completed_payment
    @order.payments.find_by(status: "completed")
  end

  def assert_payment_rejected_for(status)
    sign_in @owner
    @order.update!(status: status)

    get order_path(@order)

    assert_response :success
    assert_select "select[name='payment[payment_method]']",
      count: 0

    assert_no_difference "Payment.count" do
      record_payment("cash")
    end

    assert_response :see_other
    assert_nil completed_payment
    assert_equal status, @order.reload.status
  end
end
