class ReportsController < ApplicationController
  before_action :authenticate_user!

  def index
    authorize :report, :index?

    @selected_date = selected_date
    day_range = @selected_date.all_day

    orders = current_user.restaurant.orders.where(
      created_at: day_range
    )

    payments = Payment.joins(:order).where(
      orders: { restaurant_id: current_user.restaurant_id },
      status: "completed",
      paid_at: day_range
    )

    @total_orders = orders.count
    @total_revenue = payments.sum(:amount)
    @orders_by_status = orders.group(:status).count
  end

  private

  def selected_date
    return Date.current if params[:date].blank?

    Date.iso8601(params[:date])
  rescue ArgumentError
    Date.current
  end
end
