# This file should ensure the existence of records required to run the application in every environment (production,
# development, test). The code here should be idempotent so that it can be executed at any point in every environment.
# The data can then be loaded with the bin/rails db:seed command (or created alongside the database with db:setup).
#
# Example:
#
#   ["Action", "Comedy", "Drama", "Horror"].each do |genre_name|
#     MovieGenre.find_or_create_by!(name: genre_name)
#   end

# Create predefined roles.
roles = %w[Owner Manager Staff].index_with do |role_name|
  Role.find_or_create_by!(name: role_name)
end

# Create predefined permissions with their descriptions.
permission_data = {
    "manage_staff" => "Create, update and manage restaurant staff",
    "manage_menu" => "Create, update and manage menu categories and items",
    "create_orders" => "Create customer orders",
    "update_order_status" => "Update the status of restaurant orders",
    "record_payments" => "Record cash and card payments",
    "view_reports" => "View restaurant reports and sales summaries"
}

permissions = permission_data.each_with_object({}) do |(permission_name, description), records|
  permission = Permission.find_or_initialize_by(name: permission_name)

  permission.description = description
  permission.save!

  records[permission_name] = permission
end

# Define which permissions belong to each role.
role_permissions = {
  "Owner" => %w[
    manage_staff
    manage_menu
    create_orders
    update_order_status
    record_payments
    view_reports
  ],

  "Manager" => %w[
    manage_menu
    create_orders
    update_order_status
    record_payments
    view_reports
  ],

  "Staff" => %w[
    create_orders
    update_order_status
    record_payments
  ]
}

# Create role-permission mappings.
role_permissions.each do |role_name, permission_names|
  permission_names.each do |permission_name|
    RolePermission.find_or_create_by!(
      role: roles[role_name],
      permission: permissions[permission_name]
    )
  end
end
