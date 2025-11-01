require 'rails_helper'

RSpec.describe Subscription, type: :model do
  let(:account) { Account.create!(name: 'Test Account') }
  let(:product) { Product.create!(name: 'Test Product') }

  it 'requires all fields' do
    expect(Subscription.new).not_to be_valid
  end

  it 'validates expires_at after issued_at' do
    subscription = Subscription.new(account: account, product: product, number_of_licenses: 5,
                         issued_at: 1.year.from_now, expires_at: 1.month.ago)
    expect(subscription).not_to be_valid
  end

  it 'validates expires_at in future' do
    subscription = Subscription.new(account: account, product: product, number_of_licenses: 5,
                         issued_at: 2.months.ago, expires_at: 1.month.ago)
    expect(subscription).not_to be_valid
  end

  it 'allows valid subscription' do
    subscription = Subscription.new(account: account, product: product, number_of_licenses: 5,
                         issued_at: 1.month.ago, expires_at: 1.year.from_now)
    expect(subscription).to be_valid
  end

  it 'has active scope' do
    subscription = Subscription.create!(account: account, product: product, number_of_licenses: 5,
                             issued_at: 1.month.ago, expires_at: 1.year.from_now)
    expect(Subscription.active).to include(subscription)
  end

  it 'excludes expired from active' do
    expired = Subscription.new(account: account, product: product, number_of_licenses: 5,
                               issued_at: 2.months.ago, expires_at: 1.month.ago)
    expired.save(validate: false)
    expect(Subscription.active.count).to eq(0)
  end
end
