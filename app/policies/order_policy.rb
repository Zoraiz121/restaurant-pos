class OrderPolicy < ApplicationPolicy
  def index?
    has_permission?(:create_orders)
  end

  def show?
    has_permission?(:create_orders) && same_restaurant?
  end

  def create?
    has_permission?(:create_orders) && same_restaurant?
  end

  def update_status?
    has_permission?(:update_order_status) && same_restaurant?
  end

  class Scope < ApplicationPolicy::Scope
    def resolve
      return scope.none unless user.has_permission?(:create_orders)

      scope.where(restaurant_id: user.restaurant_id)
    end
  end
end
