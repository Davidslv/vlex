require 'rails_helper'

RSpec.describe LicenseAssignment, type: :model do
  let(:account) { Account.create!(name: 'Test Account') }
  let(:user) { User.create!(name: 'Test User', email: 'user@test.com', account: account) }
  let(:product) { Product.create!(name: 'Test Product') }

  it 'requires account, user, product' do
    expect(LicenseAssignment.new).not_to be_valid
  end

  it 'validates user belongs to account' do
    other_account = Account.create!(name: 'Other Account')
    license_assignment = LicenseAssignment.new(account: other_account, user: user, product: product)
    expect(license_assignment).not_to be_valid
  end

  it 'prevents duplicate when subscription active' do
    Subscription.create!(account: account, product: product, number_of_licenses: 5,
                         issued_at: 1.month.ago, expires_at: 1.year.from_now)
    LicenseAssignment.create!(account: account, user: user, product: product)

    duplicate = LicenseAssignment.new(account: account, user: user, product: product)
    expect(duplicate).not_to be_valid
  end

  it 'allows duplicate when subscription inactive' do
    Subscription.create!(account: account, product: product, number_of_licenses: 5,
                         issued_at: 1.month.from_now, expires_at: 1.year.from_now)
    LicenseAssignment.create!(account: account, user: user, product: product)

    duplicate = LicenseAssignment.new(account: account, user: user, product: product)
    expect(duplicate).to be_valid
  end
end
