class PaymentPolicy < ApplicationPolicy
  def create?
    has_permission?(:record_payments) && same_restaurant?
  end

  private

  def same_restaurant?
    record.order&.restaurant_id == user.restaurant_id
  end
end
