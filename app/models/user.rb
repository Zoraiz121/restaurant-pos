class User < ApplicationRecord
  devise :database_authenticatable, :recoverable, :rememberable, :validatable

  belongs_to :restaurant
  belongs_to :role

  has_many :orders
  has_many :payments
end
