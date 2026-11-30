class OrderItem < ApplicationRecord
  belongs_to :order
  belongs_to :menu_item, optional: true

  # Preserve the menu item's name as it appeared when the order was created.
  validates :item_name, presence: true

  # The unit price must be present and cannot be negative.
  validates :unit_price,
            presence: true

  validates :unit_price,
            numericality: { greater_than_or_equal_to: 0 },
            allow_blank: true

  # An order item must have a positive whole-number quantity.
  validates :quantity,
            presence: true,
            numericality: {
              only_integer: true,
              greater_than: 0
            }

  # Store a valid, non-negative line total for this order item.
  validates :line_total,
            presence: true

  validates :line_total,
            numericality: { greater_than_or_equal_to: 0 },
            allow_blank: true

  validate :line_total_matches_quantity_and_unit_price
  validate :menu_item_belongs_to_order_restaurant

  private

  # Ensure the stored line total matches the price and quantity.
  # This prevents inconsistent order calculations.
  def line_total_matches_quantity_and_unit_price
    return if unit_price.nil? || quantity.nil? || line_total.nil?
    return unless quantity.is_a?(Integer) && quantity.positive?

    expected_total = unit_price * quantity

    unless line_total == expected_total
      errors.add(:line_total, "must equal unit price multiplied by quantity")
    end
  end

  # A menu item can only be added to an order belonging to
  # the same restaurant. This prevents cross-restaurant data access.
  def menu_item_belongs_to_order_restaurant
    # Historical order items may no longer have an associated menu item.
    return unless menu_item && order

    unless menu_item.menu_category.restaurant_id == order.restaurant_id
      errors.add(:menu_item, "must belong to the same restaurant as the order")
    end
  end
end
