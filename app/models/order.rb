class Order < ApplicationRecord
  # STATE MACHINE
  STATUS_TRANSITIONS = {
  "pending" => %w[preparing cancelled].freeze,
  "preparing" => %w[ready].freeze,
  "ready" => %w[completed].freeze,
  "completed" => [].freeze,
  "cancelled" => [].freeze
  }.freeze

  belongs_to :restaurant
  belongs_to :user

  has_many :order_items, dependent: :destroy
  has_many :payments, dependent: :restrict_with_error

  validates :status, presence: true
  validates :status, inclusion: {
    in: %w[pending preparing ready completed cancelled]
  }, allow_blank: true

  validates :total_amount, presence: true
  validates :total_amount, numericality: {
    greater_than_or_equal_to: 0
  }, allow_nil: true

  validate :user_belongs_to_same_restaurant

  # custom method

  def create_with_items!(items)
    unless new_record?
      errors.add(:base, "Order has already been created")
      raise ActiveRecord::RecordInvalid.new(self)
    end

    if items.blank?
      errors.add(:base, "Order must contain at least one item")
      raise ActiveRecord::RecordInvalid.new(self)
    end

    self.status = "pending"
    self.total_amount = 0

    Order.transaction(requires_new: true) do
      items.each do |item|
        menu_item = restaurant.menu_items
          .where(availability_status: "available")
          .find_by(id: item[:menu_item_id])

        unless menu_item
          errors.add(:base, "Menu item is invalid or unavailable")
          raise ActiveRecord::RecordInvalid.new(self)
        end

        quantity = item[:quantity].to_s

        unless quantity.match?(/\A[1-9]\d*\z/) &&
            quantity.to_i <= 2_147_483_647
          errors.add(:base, "Quantity must be a valid positive integer")
          raise ActiveRecord::RecordInvalid.new(self)
        end

        quantity = quantity.to_i
        line_total = menu_item.price * quantity

        if total_amount + line_total > BigDecimal("99999999.99")
          errors.add(:base, "Order amount exceeds the allowed limit")
          raise ActiveRecord::RecordInvalid.new(self)
        end

        order_items.build(
          menu_item: menu_item,
          item_name: menu_item.name,
          unit_price: menu_item.price,
          quantity: quantity,
          line_total: line_total
        )

        self.total_amount += line_total
      end

      save!
    end

    self
  end

  def allowed_next_statuses
    STATUS_TRANSITIONS.fetch(status, [])
  end

  private

  def user_belongs_to_same_restaurant
    return unless restaurant && user

    unless user.restaurant_id == restaurant_id
      errors.add(:user, "must belong to the same restaurant")
    end
  end
end
