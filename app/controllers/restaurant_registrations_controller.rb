
class RestaurantRegistrationsController < ApplicationController
before_action :redirect_authenticated_user
  def new
    @restaurant = Restaurant.new
    @owner = User.new
  end

  def create
    @restaurant = Restaurant.new(restaurant_params)
    @owner = @restaurant.users.build(owner_params)

    # Assign the Owner role on the server so users cannot
    # choose or manipulate their own registration role.
    @owner.role = Role.find_by!(name: "Owner")

    # Save the restaurant and its owner as one operation.
    # If either record is invalid, the entire transaction rolls back.
    ActiveRecord::Base.transaction do
      @restaurant.save!
      @owner.save!
    end

    redirect_to new_user_session_path,
                notice: "Restaurant registered successfully. Please sign in."
  rescue ActiveRecord::RecordInvalid
    render :new, status: :unprocessable_entity
  end

  private

  def restaurant_params
    params.require(:restaurant).permit(
      :name,
      :email,
      :phone_number,
      :address
    )
  end

  def owner_params
    params.require(:user).permit(
      :name,
      :email,
      :password,
      :password_confirmation
    )
  end

  def redirect_authenticated_user
  return unless user_signed_in?

  redirect_to dashboard_path,
              alert: "You are already signed in.",
              status: :see_other
end
end
