require 'rails_helper'

RSpec.describe LicenseAssignment, type: :model do
  let(:account) { Account.create!(name: 'Test Account') }
  let(:user) { User.create!(name: 'Test User', email: 'test@example.com', account: account) }
  let(:product) { Product.create!(name: 'Test Product') }

  describe 'validations' do
    it 'requires an account_id' do
      assignment = LicenseAssignment.new(user: user, product: product)
      expect(assignment).not_to be_valid
      expect(assignment.errors[:account_id]).to include("can't be blank")
    end

    it 'requires a user_id' do
      assignment = LicenseAssignment.new(account: account, product: product)
      expect(assignment).not_to be_valid
      expect(assignment.errors[:user_id]).to include("can't be blank")
    end

    it 'requires a product_id' do
      assignment = LicenseAssignment.new(account: account, user: user)
      expect(assignment).not_to be_valid
      expect(assignment.errors[:product_id]).to include("can't be blank")
    end

    it 'validates that user belongs to the specified account' do
      other_account = Account.create!(name: 'Other Account')
      assignment = LicenseAssignment.new(account: other_account, user: user, product: product)
      expect(assignment).not_to be_valid
      expect(assignment.errors[:user]).to be_present
    end

    it 'prevents duplicate active license assignments when active subscription exists' do
      # Create an active subscription
      subscription = Subscription.create!(
        account: account,
        product: product,
        number_of_licenses: 10,
        issued_at: 1.month.ago,
        expires_at: 1.year.from_now
      )

      # Create first license assignment
      LicenseAssignment.create!(account: account, user: user, product: product)

      # Try to create duplicate while subscription is active
      duplicate = LicenseAssignment.new(account: account, user: user, product: product)
      expect(duplicate).not_to be_valid
      expect(duplicate.errors[:base]).to include('User already has an active license for this product')
    end

    it 'allows assignment when no active subscription exists' do
      # Create license assignment without active subscription (should work)
      assignment = LicenseAssignment.new(account: account, user: user, product: product)
      # This should be valid because there's no active subscription to conflict with
      # But actually, we might want to require an active subscription to assign licenses
      # For now, let's just test the duplicate prevention
      expect(assignment).to be_valid
    end
  end

  describe 'associations' do
    it 'belongs to an account' do
      assignment = LicenseAssignment.create!(account: account, user: user, product: product)
      expect(assignment).to respond_to(:account)
      expect(assignment.account).to eq(account)
    end

    it 'belongs to a user' do
      assignment = LicenseAssignment.create!(account: account, user: user, product: product)
      expect(assignment).to respond_to(:user)
      expect(assignment.user).to eq(user)
    end

    it 'belongs to a product' do
      assignment = LicenseAssignment.create!(account: account, user: user, product: product)
      expect(assignment).to respond_to(:product)
      expect(assignment.product).to eq(product)
    end
  end
end
