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

    it 'requires issued_at' do
      subscription = Subscription.new(
        account: account,
        product: product,
        number_of_licenses: 5,
        expires_at: 1.year.from_now
      )
      expect(subscription).not_to be_valid
      expect(subscription.errors[:issued_at]).to include("can't be blank")
    end

    it 'requires expires_at' do
      subscription = Subscription.new(
        account: account,
        product: product,
        number_of_licenses: 5,
        issued_at: 1.month.ago
      )
      expect(subscription).not_to be_valid
      expect(subscription.errors[:expires_at]).to include("can't be blank")
    end

    it 'validates that expires_at is after issued_at' do
      subscription = Subscription.new(
        account: account,
        product: product,
        number_of_licenses: 5,
        issued_at: 1.year.from_now,
        expires_at: 1.month.ago
      )
      expect(subscription).not_to be_valid
      expect(subscription.errors[:expires_at]).to include('must be after the issued date')
    end

    it 'allows expires_at to be after issued_at' do
      subscription = Subscription.new(
        account: account,
        product: product,
        number_of_licenses: 5,
        issued_at: 1.month.ago,
        expires_at: 1.year.from_now
      )
      expect(subscription).to be_valid
    end

    it 'validates that expires_at is in the future' do
      subscription = Subscription.new(
        account: account,
        product: product,
        number_of_licenses: 5,
        issued_at: 2.months.ago,
        expires_at: 1.month.ago
      )
      expect(subscription).not_to be_valid
      expect(subscription.errors[:expires_at]).to include('must be in the future')
    end

    it 'allows expires_at to be in the future' do
      subscription = Subscription.new(
        account: account,
        product: product,
        number_of_licenses: 5,
        issued_at: Time.current,
        expires_at: 1.year.from_now
      )
      expect(subscription).to be_valid
    end

    it 'validates both that expires_at is after issued_at and in the future' do
      subscription = Subscription.new(
        account: account,
        product: product,
        number_of_licenses: 5,
        issued_at: 1.year.from_now,
        expires_at: 1.month.ago
      )
      expect(subscription).not_to be_valid
      expect(subscription.errors[:expires_at]).to include('must be after the issued date')
      expect(subscription.errors[:expires_at]).to include('must be in the future')
    end
  end

  describe 'associations' do
    it 'belongs to an account' do
      subscription = Subscription.create!(
        account: account,
        product: product,
        number_of_licenses: 5,
        issued_at: 1.month.ago,
        expires_at: 1.year.from_now
      )
      expect(subscription).to respond_to(:account)
      expect(subscription.account).to eq(account)
    end

    it 'belongs to a product' do
      subscription = Subscription.create!(
        account: account,
        product: product,
        number_of_licenses: 5,
        issued_at: 1.month.ago,
        expires_at: 1.year.from_now
      )
      expect(subscription).to respond_to(:product)
      expect(subscription.product).to eq(product)
    end
  end
end

