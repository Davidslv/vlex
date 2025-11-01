class AddPerformanceIndexesToLicenseTables < ActiveRecord::Migration[8.0]
  def change
    add_index :subscriptions, [:account_id, :product_id],
              name: "index_subscriptions_on_account_and_product"

    add_index :subscriptions, [:account_id, :issued_at, :expires_at],
              name: "index_subscriptions_on_account_and_active_period"

    add_index :license_assignments, [:account_id, :product_id, :user_id],
              name: "index_license_assignments_on_account_product_user",
              unique: true

    add_index :license_assignments, [:account_id, :product_id],
              name: "index_license_assignments_on_account_and_product"
  end
end
