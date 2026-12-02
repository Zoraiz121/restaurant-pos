class PaymentsController < ApplicationController
  before_action :authenticate_user!

  def create
    @order = current_user.restaurant.orders.find(params[:order_id])

    @payment = @order.payments.build(
      user: current_user,
      amount: @order.total_amount,
      payment_method: payment_params[:payment_method],
      status: "completed"
    )

    authorize @payment

    @order.with_lock do
      if @order.status != "completed"
        redirect_to order_path(@order),
          alert: "Only completed orders can receive payments.",
          status: :see_other

      elsif @order.payments.exists?(status: "completed")
        redirect_to order_path(@order),
          alert: "Payment has already been recorded.",
          status: :see_other

      elsif @payment.save
        redirect_to order_path(@order),
          notice: "Payment recorded successfully.",
          status: :see_other

      else
        redirect_to order_path(@order),
          alert: @payment.errors.full_messages.to_sentence,
          status: :see_other
      end
    end
  end

  private

  def payment_params
    params.require(:payment).permit(:payment_method)
  end
end
