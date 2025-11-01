class User < ApplicationRecord
  belongs_to :account
  has_many :license_assignments, dependent: :destroy

  validates :name, presence: true
  validates :email, presence: true, uniqueness: true
  validates :account_id, presence: true

  # Returns products for which this user has active licenses in the given account
  def active_products_for_account(account)
    license_assignments
      .where(account: account)
      .includes(:product)
      .select { |assignment|
        Subscription.where(account: account, product: assignment.product).active.exists?
      }
      .map(&:product)
  end
end
