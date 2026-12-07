# frozen_string_literal: true

class UserPolicy < ApplicationPolicy
  def index?
    has_permission?(:manage_staff)
  end

  def new?
    has_permission?(:manage_staff)
  end

  def create?
    has_permission?(:manage_staff) &&
      same_restaurant? &&
      allowed_staff_role?
  end

  def edit?
    has_permission?(:manage_staff) &&
      same_restaurant? &&
      allowed_staff_role?
  end

  def update?
    edit?
  end

  def deactivate?
   update?
  end

  def reactivate?
   update?
  end

  class Scope < ApplicationPolicy::Scope
    def resolve
      return scope.none unless user.has_permission?(:manage_staff)

      scope.where(restaurant_id: user.restaurant_id)
    end
  end

  private

  def allowed_staff_role?
    %w[Manager Staff].include?(record.role&.name)
  end
end
