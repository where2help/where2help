class RemoveApiTokenFromUsers < ActiveRecord::Migration[5.2]
  def change
    remove_index :users, column: :api_token, name: "index_users_on_api_token", where: "(deleted_at IS NULL)"
    remove_column :users, :api_token, :string
    remove_column :users, :api_token_valid_until, :datetime
  end
end
