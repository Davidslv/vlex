class Subscription < ApplicationRecord
  belongs_to :account
  belongs_to :product

  validates :account_id, presence: true
  validates :product_id, presence: true
  validates :number_of_licenses, presence: true, numericality: { greater_than_or_equal_to: 0 }
  validates :issued_at, presence: true
  validates :expires_at, presence: true
  validate :expires_at_after_issued_at
  validate :expires_at_in_future

  scope :active, -> {
    where('issued_at <= ? AND expires_at > ?', Time.current, Time.current)
  }

  def active?
    issued_at <= Time.current && expires_at > Time.current
  end

  private

  def expires_at_after_issued_at
    return unless issued_at.present? && expires_at.present?

    if expires_at <= issued_at
      errors.add(:expires_at, 'must be after the issued date')
    end
  end

  def expires_at_in_future
    return unless expires_at.present?

    if expires_at <= Time.current
      errors.add(:expires_at, 'must be in the future')
    end
  end
end
