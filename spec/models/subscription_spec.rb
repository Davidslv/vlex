require 'rails_helper'

RSpec.describe Subscription, type: :model do
  let(:account) { Account.create!(name: 'Test Account') }
  let(:product) { Product.create!(name: 'Test Product') }

  describe 'validations' do
    it 'requires an account_id' do
      subscription = Subscription.new(product: product, number_of_licenses: 5)
      expect(subscription).not_to be_valid
      expect(subscription.errors[:account_id]).to include("can't be blank")
    end

    it 'requires a product_id' do
      subscription = Subscription.new(account: account, number_of_licenses: 5)
      expect(subscription).not_to be_valid
      expect(subscription.errors[:product_id]).to include("can't be blank")
    end

    it 'requires number_of_licenses' do
      subscription = Subscription.new(account: account, product: product)
      expect(subscription).not_to be_valid
      expect(subscription.errors[:number_of_licenses]).to include("can't be blank")
    end
  end

  describe 'associations' do
    it 'belongs to an account' do
      subscription = Subscription.create!(account: account, product: product, number_of_licenses: 5)
      expect(subscription).to respond_to(:account)
      expect(subscription.account).to eq(account)
    end

    it 'belongs to a product' do
      subscription = Subscription.create!(account: account, product: product, number_of_licenses: 5)
      expect(subscription).to respond_to(:product)
      expect(subscription.product).to eq(product)
    end
  end
end

