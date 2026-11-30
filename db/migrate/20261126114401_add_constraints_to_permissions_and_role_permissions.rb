
class AddConstraintsToPermissionsAndRolePermissions < ActiveRecord::Migration[7.2]
  def change
    change_column_null :permissions, :name, false

    add_index :permissions, :name, unique: true

    add_index :role_permissions,
              [ :role_id, :permission_id ],
              unique: true
  end
end
