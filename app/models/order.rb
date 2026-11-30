class Order < ApplicationRecord
  belongs_to :restaurant
  belongs_to :user

  # Delete associated order items when an order is deleted.
  has_many :order_items, dependent: :destroy

  # Prevent order deletion when payment records exist
  # to preserve financial transaction history.
  has_many :payments, dependent: :restrict_with_error

# Ensure the order has a status.
validates :status, presence: true

  # Only allow predefined order statuses to maintain
  # consistency throughout the order lifecycle.
validates :status,
          inclusion: {
            in: %w[pending preparing ready completed cancelled]},
            allow_blank: true # tells Rails to skip the inclusion check when the status is blank.
          
# Ensure the order total is present.
validates :total_amount, presence: true

  # Ensure the order total is present and cannot be negative.
  validates :total_amount,
            numericality: { greater_than_or_equal_to: 0},
            allow_nil: true
        
  # Prevent staff members from creating orders
  # for restaurants they do not belong to.
  validate :user_belongs_to_same_restaurant

  private

  # Custom validation to ensure the staff member
  # belongs to the same restaurant as the order.
  def user_belongs_to_same_restaurant

    # Stop the validation if either association is missing.
    # The belongs_to validation will handle missing associations.
    return unless restaurant && user

    # Compare the restaurant ID of the staff member
    # with the restaurant ID assigned to the order.
    unless user.restaurant_id == restaurant_id

      # Add a validation error if the IDs don't match.
      errors.add(:user, "must belong to the same restaurant")
    end
  end
end
