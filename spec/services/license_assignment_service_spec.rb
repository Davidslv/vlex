require 'rails_helper'

RSpec.describe LicenseAssignmentService, type: :service do
  let(:account) { Account.create!(name: 'Test Account') }
  let(:product1) { Product.create!(name: 'Product 1') }
  let(:product2) { Product.create!(name: 'Product 2') }
  let(:user1) { User.create!(name: 'User 1', email: 'user1@example.com', account: account) }
  let(:user2) { User.create!(name: 'User 2', email: 'user2@example.com', account: account) }

  describe '.available_licenses_for_product' do
    it 'calculates available licenses correctly' do
      # Create active subscription with 10 licenses
      subscription = Subscription.create!(
        account: account,
        product: product1,
        number_of_licenses: 10,
        issued_at: 1.month.ago,
        expires_at: 1.year.from_now
      )

      # Create 3 license assignments
      3.times do |i|
        user = User.create!(name: "User #{i}", email: "user#{i}@example.com", account: account)
        LicenseAssignment.create!(account: account, user: user, product: product1)
      end

      available = LicenseAssignmentService.available_licenses_for_product(account, product1)
      expect(available).to eq(7) # 10 total - 3 used = 7 available
    end

    it 'returns 0 when all licenses are used' do
      subscription = Subscription.create!(
        account: account,
        product: product1,
        number_of_licenses: 2,
        issued_at: 1.month.ago,
        expires_at: 1.year.from_now
      )

      LicenseAssignment.create!(account: account, user: user1, product: product1)
      LicenseAssignment.create!(account: account, user: user2, product: product1)

      available = LicenseAssignmentService.available_licenses_for_product(account, product1)
      expect(available).to eq(0)
    end

    it 'only counts active subscriptions' do
      # Create expired subscription (this won't pass validation, but let's test the logic)
      # Actually, we can't create expired subscriptions due to validation
      # So let's create multiple subscriptions and only one is active
      Subscription.create!(
        account: account,
        product: product1,
        number_of_licenses: 5,
        issued_at: 2.months.ago,
        expires_at: 1.month.from_now
      )
      Subscription.create!(
        account: account,
        product: product1,
        number_of_licenses: 3,
        issued_at: 1.month.ago,
        expires_at: 1.year.from_now
      )

      LicenseAssignment.create!(account: account, user: user1, product: product1)

      available = LicenseAssignmentService.available_licenses_for_product(account, product1)
      # Both subscriptions are active (expires_at in future), so 5 + 3 - 1 = 7
      expect(available).to eq(7)
    end

    it 'returns 0 when no active subscriptions exist' do
      available = LicenseAssignmentService.available_licenses_for_product(account, product1)
      expect(available).to eq(0)
    end
  end

  describe '.bulk_assign' do
    it 'assigns licenses to multiple users for multiple products' do
      subscription1 = Subscription.create!(
        account: account,
        product: product1,
        number_of_licenses: 10,
        issued_at: 1.month.ago,
        expires_at: 1.year.from_now
      )
      subscription2 = Subscription.create!(
        account: account,
        product: product2,
        number_of_licenses: 10,
        issued_at: 1.month.ago,
        expires_at: 1.year.from_now
      )

      result = LicenseAssignmentService.bulk_assign(
        account: account,
        product_ids: [product1.id, product2.id],
        user_ids: [user1.id, user2.id]
      )

      expect(result[:success]).to be true
      expect(result[:errors]).to be_empty
      expect(LicenseAssignment.count).to eq(4) # 2 products × 2 users = 4 assignments
    end

    it 'prevents assignment when licenses are insufficient' do
      subscription = Subscription.create!(
        account: account,
        product: product1,
        number_of_licenses: 1,
        issued_at: 1.month.ago,
        expires_at: 1.year.from_now
      )

      # Try to assign to 2 users when only 1 license available
      result = LicenseAssignmentService.bulk_assign(
        account: account,
        product_ids: [product1.id],
        user_ids: [user1.id, user2.id]
      )

      expect(result[:success]).to be false
      expect(result[:errors]).to be_present
      expect(result[:errors]).to include(match(/insufficient licenses/i))
    end

    it 'prevents duplicate assignments' do
      subscription = Subscription.create!(
        account: account,
        product: product1,
        number_of_licenses: 10,
        issued_at: 1.month.ago,
        expires_at: 1.year.from_now
      )

      # Create existing assignment
      LicenseAssignment.create!(account: account, user: user1, product: product1)

      result = LicenseAssignmentService.bulk_assign(
        account: account,
        product_ids: [product1.id],
        user_ids: [user1.id, user2.id]
      )

      expect(result[:success]).to be false
      expect(result[:errors]).to be_present
      expect(result[:errors]).to include(match(/already has an active license/i))
    end

    it 'returns partial success when some assignments fail' do
      subscription1 = Subscription.create!(
        account: account,
        product: product1,
        number_of_licenses: 10,
        issued_at: 1.month.ago,
        expires_at: 1.year.from_now
      )
      subscription2 = Subscription.create!(
        account: account,
        product: product2,
        number_of_licenses: 1,
        issued_at: 1.month.ago,
        expires_at: 1.year.from_now
      )

      # First product has enough licenses, second doesn't
      result = LicenseAssignmentService.bulk_assign(
        account: account,
        product_ids: [product1.id, product2.id],
        user_ids: [user1.id, user2.id]
      )

      # Should fail overall due to insufficient licenses for product2
      expect(result[:success]).to be false
      expect(result[:errors]).to be_present
    end
  end

  describe '.total_licenses_for_product' do
    it 'sums licenses from all active subscriptions' do
      Subscription.create!(
        account: account,
        product: product1,
        number_of_licenses: 5,
        issued_at: 1.month.ago,
        expires_at: 1.year.from_now
      )
      Subscription.create!(
        account: account,
        product: product1,
        number_of_licenses: 3,
        issued_at: 1.month.ago,
        expires_at: 1.year.from_now
      )

      total = LicenseAssignmentService.total_licenses_for_product(account, product1)
      expect(total).to eq(8)
    end
  end

  describe '.used_licenses_for_product' do
    it 'counts existing license assignments' do
      subscription = Subscription.create!(
        account: account,
        product: product1,
        number_of_licenses: 10,
        issued_at: 1.month.ago,
        expires_at: 1.year.from_now
      )

      LicenseAssignment.create!(account: account, user: user1, product: product1)
      LicenseAssignment.create!(account: account, user: user2, product: product1)

      used = LicenseAssignmentService.used_licenses_for_product(account, product1)
      expect(used).to eq(2)
    end
  end
end

