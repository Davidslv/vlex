require 'rails_helper'

RSpec.describe User, type: :model do
  let(:account) { Account.create!(name: 'Test Account') }

  describe 'validations' do
    it 'requires a name' do
      user = User.new(email: 'test@example.com', account: account)
      expect(user).not_to be_valid
      expect(user.errors[:name]).to include("can't be blank")
    end

    it 'requires an email' do
      user = User.new(name: 'Test User', account: account)
      expect(user).not_to be_valid
      expect(user.errors[:email]).to include("can't be blank")
    end

    it 'requires an account_id' do
      user = User.new(name: 'Test User', email: 'test@example.com')
      expect(user).not_to be_valid
      expect(user.errors[:account_id]).to include("can't be blank")
    end

    it 'requires a unique email' do
      User.create!(name: 'Test User', email: 'test@example.com', account: account)
      duplicate_user = User.new(name: 'Another User', email: 'test@example.com', account: account)
      expect(duplicate_user).not_to be_valid
      expect(duplicate_user.errors[:email]).to include('has already been taken')
    end
  end

  describe 'associations' do
    it 'belongs to an account' do
      user = User.create!(name: 'Test User', email: 'test@example.com', account: account)
      expect(user).to respond_to(:account)
      expect(user.account).to eq(account)
    end

    it 'has many license_assignments' do
      user = User.create!(name: 'Test User', email: 'test@example.com', account: account)
      expect(user).to respond_to(:license_assignments)
    end
  end

  describe '#active_products_for_account' do
    let(:user) { User.create!(name: 'Test User', email: 'test@example.com', account: account) }
    let(:product) { Product.create!(name: 'Test Product', description: 'A test product') }
    let(:other_account) { Account.create!(name: 'Other Account') }

    context 'when user has active license for a product' do
      before do
        subscription = Subscription.create!(
          account: account,
          product: product,
          number_of_licenses: 10,
          issued_at: 1.month.ago,
          expires_at: 1.year.from_now
        )
        LicenseAssignment.create!(
          account: account,
          user: user,
          product: product
        )
      end

      it 'returns products with active subscriptions' do
        active_products = user.active_products_for_account(account)
        expect(active_products).to include(product)
      end
    end

    context 'when user has license but subscription has not started' do
      before do
        subscription = Subscription.create!(
          account: account,
          product: product,
          number_of_licenses: 10,
          issued_at: 1.month.from_now, # Future issue date
          expires_at: 1.year.from_now
        )
        LicenseAssignment.create!(
          account: account,
          user: user,
          product: product
        )
      end

      it 'does not return products with inactive subscriptions' do
        active_products = user.active_products_for_account(account)
        expect(active_products).not_to include(product)
      end
    end

    context 'when user has no license assignments' do
      it 'returns an empty array' do
        active_products = user.active_products_for_account(account)
        expect(active_products).to be_empty
      end
    end

    context 'when checking a different account' do
      let(:other_product) { Product.create!(name: 'Other Product', description: 'Another product') }

      before do
        subscription = Subscription.create!(
          account: account,
          product: product,
          number_of_licenses: 10,
          issued_at: 1.month.ago,
          expires_at: 1.year.from_now
        )
        LicenseAssignment.create!(
          account: account,
          user: user,
          product: product
        )
      end

      it 'only returns products for the specified account' do
        active_products = user.active_products_for_account(other_account)
        expect(active_products).to be_empty
      end
    end
  end
end

