require 'rails_helper'

RSpec.describe Product, type: :model do
  it 'requires a name' do
    expect(Product.new).not_to be_valid
  end

  it 'has bulk_assign! method' do
    account = Account.create!(name: 'Test Account')
    product = Product.create!(name: 'Test Product')
    user = User.create!(name: 'Test User', email: 'user@test.com', account: account)
    Subscription.create!(account: account, product: product, number_of_licenses: 5,
                         issued_at: 1.month.ago, expires_at: 1.year.from_now)

    result = product.bulk_assign!([user], account)
    expect(result[:success]).to be true
  end

  it 'validates license availability in bulk_assign!' do
    account = Account.create!(name: 'Test Account')
    product = Product.create!(name: 'Test Product')
    users = 2.times.map { |i| User.create!(name: "User #{i}", email: "user#{i}@test.com", account: account) }
    Subscription.create!(account: account, product: product, number_of_licenses: 1,
                         issued_at: 1.month.ago, expires_at: 1.year.from_now)

    result = product.bulk_assign!(users, account)
    expect(result[:success]).to be false
  end
end
