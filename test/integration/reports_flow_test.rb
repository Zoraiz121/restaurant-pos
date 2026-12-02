require "test_helper"

class ReportsFlowTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers

  setup do
    @owner = users(:owner_a)
    @manager = users(:manager_a)
    @staff = users(:staff_a)
    @foreign_owner = users(:owner_b)

    @restaurant = restaurants(:restaurant_a)
    @foreign_restaurant = restaurants(:restaurant_b)

    @date = Date.current
    @report_time = @date.in_time_zone.noon

    @existing_order = orders(:order_a)
    @existing_order.update!(
      created_at: @report_time,
      status: "pending"
    )
  end

  test "owner can access reports" do
    sign_in @owner

    get reports_path

    assert_response :success
    assert_select "h1", text: "Daily Reports"
  end

  test "manager can access reports" do
    sign_in @manager

    get reports_path

    assert_response :success
    assert_select "h1", text: "Daily Reports"
  end

  test "staff cannot access reports" do
    sign_in @staff

    get reports_path

    assert_response :forbidden
  end

  test "guest cannot access reports" do
    get reports_path

    assert_response :see_other
    assert_redirected_to new_user_session_path
  end

  test "report displays correct total order count" do
    sign_in @owner

    create_order("preparing")
    create_order("completed")
    create_order("cancelled")

    get reports_path, params: { date: @date }

    assert_response :success
    assert_summary("Total Orders:", "4")
  end

  test "report calculates completed payment revenue" do
    sign_in @owner

    first_order = create_order("completed")
    second_order = create_order("completed")

    create_payment(first_order, amount: 500)
    create_payment(second_order, amount: 750)

    get reports_path, params: { date: @date }

    assert_response :success
    assert_summary("Total Recorded Revenue:", "1250.00")
  end

  test "report displays correct order status breakdown" do
    sign_in @owner

    create_order("pending")
    create_order("preparing")
    create_order("ready")
    create_order("completed")
    create_order("cancelled")

    get reports_path, params: { date: @date }

    assert_response :success

    assert_status_count("Pending", 2)
    assert_status_count("Preparing", 1)
    assert_status_count("Ready", 1)
    assert_status_count("Completed", 1)
    assert_status_count("Cancelled", 1)

    assert_summary("Total Orders:", "6")
  end

  test "report filters orders by selected date" do
    sign_in @owner

    create_order("completed")
    create_order("pending", created_at: @report_time - 1.day)
    create_order("ready", created_at: @report_time + 1.day)

    get reports_path, params: { date: @date }

    assert_response :success
    assert_summary("Total Orders:", "2")

    get reports_path, params: { date: @date - 1.day }

    assert_response :success
    assert_summary("Total Orders:", "1")
    assert_status_count("Pending", 1)
  end

  test "report calculates revenue using payment date" do
    sign_in @owner

    old_order = create_order(
      "completed",
      created_at: @report_time - 1.day
    )

    today_order = create_order("completed")

    create_payment(old_order, amount: 600)

    create_payment(
      today_order,
      amount: 400,
      paid_at: @report_time + 1.day
    )

    get reports_path, params: { date: @date }

    assert_response :success
    assert_summary("Total Recorded Revenue:", "600.00")

    get reports_path, params: { date: @date + 1.day }

    assert_response :success
    assert_summary("Total Recorded Revenue:", "400.00")
  end

  test "report excludes pending and failed payments" do
    sign_in @owner

    completed_order = create_order("completed")
    pending_order = create_order("completed")
    failed_order = create_order("completed")

    create_payment(completed_order, amount: 500)

    create_payment(
      pending_order,
      amount: 800,
      status: "pending"
    )

    create_payment(
      failed_order,
      amount: 900,
      status: "failed"
    )

    get reports_path, params: { date: @date }

    assert_response :success
    assert_summary("Total Recorded Revenue:", "500.00")
  end

  test "report excludes another restaurant data" do
    sign_in @owner

    own_order = create_order("completed")
    create_payment(own_order, amount: 500)

    foreign_order = create_order(
      "completed",
      restaurant: @foreign_restaurant,
      user: @foreign_owner
    )

    create_payment(
      foreign_order,
      amount: 900,
      user: @foreign_owner
    )

    get reports_path, params: {
      date: @date,
      restaurant_id: @foreign_restaurant.id
    }

    assert_response :success
    assert_summary("Total Orders:", "2")
    assert_summary("Total Recorded Revenue:", "500.00")
    assert_status_count("Completed", 1)
  end

  test "report displays zero when selected date has no records" do
    sign_in @owner

    get reports_path, params: { date: @date - 30.days }

    assert_response :success
    assert_summary("Total Orders:", "0")
    assert_summary("Total Recorded Revenue:", "0.00")

    Order::STATUS_TRANSITIONS.keys.each do |status|
      assert_status_count(status.humanize, 0)
    end
  end

  test "invalid report date defaults to today" do
    sign_in @owner

    get reports_path, params: { date: "invalid-date" }

    assert_response :success

    assert_select "input[name='date'][value='#{@date}']"

    assert_summary("Total Orders:", "1")
  end

  test "owner and manager dashboard display reports link" do
    [ @owner, @manager ].each do |user|
      sign_in user

      get dashboard_path

      assert_response :success

      assert_select "a[href='#{reports_path}']",
        text: "View Reports",
        count: 1

      sign_out user
    end
  end

  test "staff dashboard hides reports link" do
    sign_in @staff

    get dashboard_path

    assert_response :success
    assert_select "a[href='#{reports_path}']", count: 0
  end

  private

  def create_order(status, created_at: @report_time,
                   restaurant: @restaurant, user: @owner)
    restaurant.orders.create!(
      user: user,
      status: status,
      total_amount: 1000,
      created_at: created_at
    )
  end

  def create_payment(order, amount:, status: "completed",
                     paid_at: @report_time, user: @owner)
    order.payments.create!(
      user: user,
      amount: amount,
      payment_method: "cash",
      status: status,
      paid_at: paid_at
    )
  end

  def assert_summary(label, value)
    assert_select "p", text: /\A\s*#{Regexp.escape(label)}\s*#{Regexp.escape(value)}\s*\z/
  end

  def assert_status_count(status, count)
    assert_select "tbody tr" do |rows|
      matching_rows = rows.select do |row|
        row.css("td").first&.text&.strip == status
      end

      assert_equal 1, matching_rows.size
      assert_equal count.to_s,
        matching_rows.first.css("td").last.text.strip
    end
  end
end
