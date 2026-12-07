class StaffController < ApplicationController
  before_action :authenticate_user!
  before_action :set_staff_member,
                only: [ :edit, :update, :deactivate, :reactivate ]
  before_action :load_staff_roles,
                only: [ :new, :create, :edit, :update ]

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

  def edit
    authorize @staff_member
  end

  def update
    authorize @staff_member

    new_role = @roles.find_by(id: role_params[:role_id])

    unless new_role
      @staff_member.errors.add(:role, "must be Manager or Staff")
      return render :edit, status: :unprocessable_entity
    end

    if @staff_member.update(role: new_role)
      redirect_to staff_index_path,
                  notice: "Staff role updated successfully.",
                  status: :see_other
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def deactivate
    authorize @staff_member

    if @staff_member.update(active: false)
      redirect_to staff_index_path,
                  notice: "Staff member deactivated successfully.",
                  status: :see_other
    else
      redirect_to edit_staff_path(@staff_member),
                  alert: @staff_member.errors.full_messages.to_sentence,
                  status: :see_other
    end
  end

  def reactivate
    authorize @staff_member

    if @staff_member.update(active: true)
      redirect_to staff_index_path,
                  notice: "Staff member reactivated successfully.",
                  status: :see_other
    else
      redirect_to edit_staff_path(@staff_member),
                  alert: @staff_member.errors.full_messages.to_sentence,
                  status: :see_other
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

  def set_staff_member
    @staff_member = current_user.restaurant.users.find(params[:id])
  end

  def role_params
    params.require(:user).permit(:role_id)
  end
end
