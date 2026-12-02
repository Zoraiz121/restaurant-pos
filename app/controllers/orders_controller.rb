class OrdersController < ApplicationController
  before_action :authenticate_user!
  before_action :set_order, only: [ :show, :update_status ]

  def index
    authorize Order

    @orders = policy_scope(Order)
      .includes(:user)
      .order(created_at: :desc)
  end

  def show
    authorize @order
  end

  def new
    @order = current_user.restaurant.orders.build(
      user: current_user
    )

    authorize @order

    load_menu_items
  end

  def create
    @order = current_user.restaurant.orders.build(
      user: current_user,
      notes: order_params[:notes]
    )

    authorize @order

    @order.create_with_items!(selected_items)

    redirect_to order_path(@order),
      notice: "Order created successfully.",
      status: :see_other
  rescue ActiveRecord::RecordInvalid => e
    @order.errors.add(:base, e.message) if @order.errors.empty?

    load_menu_items

    render :new, status: :unprocessable_entity
  end

  def update_status
  authorize @order

  requested_status = params[:order][:status]

  if @order.allowed_next_statuses.include?(requested_status) &&
      @order.update(status: requested_status)
    redirect_to order_path(@order),
      notice: "Order status updated successfully.",
      status: :see_other
  else
    redirect_to order_path(@order),
      alert: "Invalid order status change.",
      status: :see_other
  end
end

  private

  def set_order
    @order = policy_scope(Order).find(params[:id])
  end

  def load_menu_items
    @menu_items = current_user.restaurant.menu_items
      .includes(:menu_category)
      .where(availability_status: "available")
      .order(:name)
  end

  def order_params
    params.require(:order).permit(
      :notes,
      items: [ :menu_item_id, :quantity ]
    )
  end

  def selected_items
    items = order_params[:items]

    return [] unless items.is_a?(Array)

    items.reject do |item|
      item[:quantity].blank? || item[:quantity].to_s == "0"
    end
  end
end
