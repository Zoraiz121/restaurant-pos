class MenuCategory < ApplicationRecord
  belongs_to :restaurant

  has_many :menu_items, dependent: :restrict_with_error

  validates :name, presence: true, uniqueness: { scope: :restaurant_id }
end
