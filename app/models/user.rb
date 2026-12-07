class User < ApplicationRecord
  devise :database_authenticatable, :recoverable, :rememberable, :validatable

  belongs_to :restaurant
  belongs_to :role

  has_many :orders
  has_many :payments

  # Checks whether the user's assigned role has the requested permission.
  # Using exists? avoids loading the entire permissions collection.
  def has_permission?(permission_name)
    role.permissions.exists?(name: permission_name.to_s)
  end

  # Prevents deactivated accounts from authenticating.
  def active_for_authentication?
    super && active?
  end

  # Returns a custom message for deactivated accounts.
  def inactive_message
    active? ? super : :account_deactivated
  end
end
