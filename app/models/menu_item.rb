class MenuItem < ApplicationRecord
  belongs_to :menu_category

  has_many :order_items, dependent: :restrict_with_error

  validates :name, presence: true

  validates :price,
            presence: true,
            numericality: { greater_than_or_equal_to: 0 }

  validates :availability_status,
            presence: true,
            inclusion: {
              in: %w[available unavailable temporarily_unavailable]
            }
end
