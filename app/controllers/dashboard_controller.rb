class DashboardController < ApplicationController
  before_action :authenticate_user!

  def index
    @restaurant = current_user.restaurant
    today_range = Date.current.all_day

    today_orders = @restaurant.orders.where(created_at: today_range)
    @today_orders_count = today_orders.count
    @orders_by_status = today_orders.group(:status).count
    @open_orders_count = @restaurant.orders.where(status: %w[pending preparing ready]).count

    @recent_orders = if policy(Order).index?
      policy_scope(Order).includes(:user).order(created_at: :desc).limit(15)
    else
      Order.none
    end

    @recent_status_counts = @recent_orders.each_with_object(Hash.new(0)) do |order, counts|
      counts[order.status] += 1
    end

    if policy(:report).index?
      @today_revenue = Payment.joins(:order).where(
        orders: { restaurant_id: @restaurant.id },
        status: "completed",
        paid_at: today_range
      ).sum(:amount)
    end

    @available_items_count = @restaurant.menu_items.where(availability_status: "available").count
    @total_items_count = @restaurant.menu_items.count
    @categories_count = @restaurant.menu_categories.count

    if policy(User).index?
      scoped_staff = policy_scope(User)
      @active_staff_count = scoped_staff.where(active: true).count
      @total_staff_count = scoped_staff.count
    end
  end
end
