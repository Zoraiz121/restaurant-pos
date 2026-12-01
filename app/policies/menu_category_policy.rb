class MenuCategoryPolicy < ApplicationPolicy
  def index?
    has_permission?(:manage_menu)
  end

  def show?
    has_permission?(:manage_menu) && same_restaurant?
  end

  def create?
    has_permission?(:manage_menu) && same_restaurant?
  end

  def update?
    has_permission?(:manage_menu) && same_restaurant?
  end

  def destroy?
    has_permission?(:manage_menu) && same_restaurant?
  end

  class Scope < ApplicationPolicy::Scope
    def resolve
      return scope.none unless user.has_permission?(:manage_menu)

      scope.where(restaurant_id: user.restaurant_id)
    end
  end
end
