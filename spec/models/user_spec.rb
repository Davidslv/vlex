require 'rails_helper'

RSpec.describe User, type: :model do
  let(:account) { Account.create!(name: 'Test') }

  it 'requires name and email' do
    expect(User.new(account: account)).not_to be_valid
  end

  it 'requires unique email' do
    User.create!(name: 'User One', email: 'test@test.com', account: account)
    expect(User.new(name: 'User Two', email: 'test@test.com', account: account)).not_to be_valid
  end

  it 'belongs to account' do
    user = User.create!(name: 'Test User', email: 'user@test.com', account: account)
    expect(user.account).to eq(account)
  end

  it 'returns active products for account' do
    user = User.create!(name: 'Test User', email: 'user@test.com', account: account)
    product = Product.create!(name: 'Test Product')
    Subscription.create!(account: account, product: product, number_of_licenses: 5,
                         issued_at: 1.month.ago, expires_at: 1.year.from_now)
    LicenseAssignment.create!(account: account, user: user, product: product)

    expect(user.active_products_for_account(account)).to include(product)
  end

  it 'does not return inactive subscription products' do
    user = User.create!(name: 'Test User', email: 'user@test.com', account: account)
    product = Product.create!(name: 'Test Product')
    Subscription.create!(account: account, product: product, number_of_licenses: 5,
                         issued_at: 1.month.from_now, expires_at: 1.year.from_now)
    LicenseAssignment.create!(account: account, user: user, product: product)

    expect(user.active_products_for_account(account)).not_to include(product)
  end
end
