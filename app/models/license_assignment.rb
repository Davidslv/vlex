class LicenseAssignment < ApplicationRecord
  belongs_to :account
  belongs_to :user
  belongs_to :product

  validates :account_id, presence: true
  validates :user_id, presence: true
  validates :product_id, presence: true
  validate :user_belongs_to_account

  private

  def user_belongs_to_account
    return unless user && account

    unless user.account_id == account_id
      errors.add(:user, 'must belong to the specified account')
    end
  end
end
