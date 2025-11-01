class LicenseAssignment < ApplicationRecord
  belongs_to :account
  belongs_to :user
  belongs_to :product

  validates :account_id, presence: true
  validates :user_id, presence: true
  validates :product_id, presence: true
  validate :user_belongs_to_account
  validate :no_duplicate_active_license

  private

  def user_belongs_to_account
    return unless user && account

    unless user.account_id == account_id
      errors.add(:user, I18n.t("activerecord.errors.models.license_assignment.attributes.user.must_belong_to_account"))
    end
  end

  def no_duplicate_active_license
    return unless account && user && product

    existing_assignment = LicenseAssignment.where(
      account: account,
      user: user,
      product: product
    ).where.not(id: id).first

    return unless existing_assignment

    # Check if there's an active subscription for this product/account
    active_subscription_exists = Subscription.where(
      account: account,
      product: product
    ).active.exists?

    if active_subscription_exists
      errors.add(:base, I18n.t("activerecord.errors.models.license_assignment.messages.user_already_has_active_license"))
    end
  end
end
