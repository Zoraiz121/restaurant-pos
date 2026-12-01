class StaffController < ApplicationController
  before_action :authenticate_user!
  before_action :load_staff_roles, only: [ :new, :create ]

  def index
    authorize User

    # Retrieve users belonging to the current restaurant.
    @staff_members = policy_scope(User)
  end

  def new
    @staff_member = current_user.restaurant.users.build

    authorize @staff_member
  end

  def create
    @staff_member = current_user.restaurant.users.build(staff_params)

    authorize @staff_member

    if @staff_member.save
      redirect_to staff_index_path,
                  notice: "Staff member created successfully."
    else
      render :new, status: :unprocessable_entity
    end
  end

  private

  def staff_params
    params.require(:user).permit(
      :name,
      :email,
      :password,
      :password_confirmation,
      :role_id
    )
  end

  def load_staff_roles
    @roles = Role.where(name: %w[Manager Staff])
  end
end
