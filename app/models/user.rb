class User < ApplicationRecord
  belongs_to :account
  has_many :license_assignments, dependent: :destroy

  validates :name, presence: true
  validates :email, presence: true, uniqueness: true
  validates :account_id, presence: true

  # Returns products for which this user has active licenses in the given account
  # Optimized to avoid N+1 queries by filtering in SQL instead of Ruby
  def active_products_for_account(account)
    # Get all active subscriptions for this account to determine which products are active
    active_subscriptions = Subscription.where(account: account).active
    active_product_ids = active_subscriptions.pluck(:product_id).uniq

    # Filter assignments to only those with active subscriptions using SQL WHERE clause
    license_assignments
      .where(account: account, product_id: active_product_ids)
      .includes(:product)
      .map(&:product)
      .uniq
  end
end
