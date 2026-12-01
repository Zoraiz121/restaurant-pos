class MenuItemPolicy < ApplicationPolicy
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

      scope.joins(:menu_category)
           .where(menu_categories: { restaurant_id: user.restaurant_id })
    end
  end

  private

  def same_restaurant?
    record.menu_category&.restaurant_id == user.restaurant_id
  end
end
