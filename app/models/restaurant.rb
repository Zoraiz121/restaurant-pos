class Restaurant < ApplicationRecord
  # Prevent deletion of a restaurant while its business records exist.
  has_many :users, dependent: :restrict_with_error
  has_many :menu_categories, dependent: :restrict_with_error
  has_many :orders, dependent: :restrict_with_error

  # Every restaurant must have a name and email.
  validates :name, presence: true
  validates :email, presence: true, uniqueness: true
end
