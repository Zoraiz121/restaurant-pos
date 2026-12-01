# frozen_string_literal: true

class ApplicationPolicy
  attr_reader :user, :record

  def initialize(user, record)
    raise Pundit::NotAuthorizedError, "You must be logged in" unless user

    @user = user
    @record = record
  end

  def index?
    false
  end

  def show?
    false
  end

  def create?
    false
  end

  def new?
    create?
  end

  def update?
    false
  end

  def edit?
    update?
  end

  def destroy?
    false
  end

  private

  # Reuses the existing database-driven RBAC permission system.
  def has_permission?(permission_name)
    user.has_permission?(permission_name)
  end

  # Checks whether a record belongs to the user's restaurant.
  def same_restaurant?
    record.restaurant_id == user.restaurant_id
  end

  class Scope
    def initialize(user, scope)
      raise Pundit::NotAuthorizedError, "You must be logged in" unless user

      @user = user
      @scope = scope
    end

    def resolve
      raise NoMethodError, "You must define #resolve in #{self.class}"
    end

    private

    attr_reader :user, :scope
  end
end
