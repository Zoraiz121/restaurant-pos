
class Payment < ApplicationRecord
  belongs_to :order
  belongs_to :user

  # Every payment record must have an amount.
  validates :amount, presence: true

  # A payment must represent a positive amount of money.
  # Zero and negative payment amounts are not meaningful transactions.
  validates :amount,
            numericality: { greater_than: 0 },
            allow_blank: true

  # Every payment must specify how it was made.
  validates :payment_method, presence: true

  # Only allow the payment methods supported by the application.
  validates :payment_method,
            inclusion: { in: %w[cash card] },
            allow_blank: true

  # Every payment must have a status.
  validates :status, presence: true

  # Only allow the payment statuses supported by the application.
  validates :status,
            inclusion: { in: %w[pending completed failed] },
            allow_blank: true

  # Prevent staff members from recording payments
  # for orders belonging to another restaurant.
  validate :user_belongs_to_same_restaurant_as_order

  # A completed payment must have a timestamp
  # so we know when the money was actually received.
  validate :completed_payment_must_have_paid_at

 # Automatically record when a payment is completed.
  before_validation :set_paid_at_when_completed

  private

  # Set the current time when a payment is completed.
  # Preserve an existing timestamp instead of overwriting it.
  def set_paid_at_when_completed
    self.paid_at = Time.current if status == "completed" && paid_at.blank?
  end
    
  # Ensure the staff member recording the payment
  # belongs to the same restaurant as the order.
  def user_belongs_to_same_restaurant_as_order
    # Skip this check if either association is missing.
    # The belongs_to validations will handle missing associations.
    return unless order && user

    # Compare the staff member's restaurant with the order's restaurant.
    unless user.restaurant_id == order.restaurant_id
      errors.add(:user, "must belong to the same restaurant as the order")
    end
  end

  # Ensure completed payments have a recorded payment time.
  def completed_payment_must_have_paid_at
    return unless status == "completed"
    return if paid_at.present?

    errors.add(:paid_at, "must be present for completed payments")
  end
end
