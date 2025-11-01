class Product < ApplicationRecord
  has_many :subscriptions, dependent: :destroy
  has_many :license_assignments, dependent: :destroy

  validates :name, presence: true

  # Quick bulk—assumes <50 records, otherwise use bg job
  # TODO: Add background job for large bulk operations
  def bulk_assign!(users, account)
    return { success: false, errors: ["No users provided"] } if users.blank?

    sub = Subscription.where(account: account, product: self).active.first
    return { success: false, errors: ["No active subscription"] } unless sub

    available = sub.number_of_licenses - LicenseAssignment.where(account: account, product: self).count
    needed = users.size
    return { success: false, errors: ["Only #{available} license(s) available"] } if needed > available

    existing = LicenseAssignment.where(account: account, product: self, user: users).pluck(:user_id)
    if existing.any?
      user_names = User.where(id: existing).pluck(:name)
      return { success: false, errors: ["#{user_names.join(', ')} already assigned"] }
    end

    assignments = users.map { |user| { account: account, product: self, user: user } }
    LicenseAssignment.create!(assignments)

    { success: true, count: assignments.size }
  rescue ActiveRecord::RecordInvalid => e
    { success: false, errors: [e.message] }
  end
end
