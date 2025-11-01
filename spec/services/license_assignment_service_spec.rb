require 'rails_helper'

RSpec.describe LicenseAssignmentService, type: :service do
  let(:account) { Account.create!(name: 'Test Account') }
  let(:product1) { Product.create!(name: 'Product 1') }
  let(:product2) { Product.create!(name: 'Product 2') }
  let(:user1) { User.create!(name: 'User 1', email: 'user1@example.com', account: account) }
  let(:user2) { User.create!(name: 'User 2', email: 'user2@example.com', account: account) }

  describe '.available_licenses_for_product' do
    it 'calculates available licenses correctly' do
      subscription = Subscription.create!(
        account: account,
        product: product1,
        number_of_licenses: 10,
        issued_at: 1.month.ago,
        expires_at: 1.year.from_now
      )

      3.times do |i|
        user = User.create!(name: "User #{i}", email: "user#{i}@example.com", account: account)
        LicenseAssignment.create!(account: account, user: user, product: product1)
      end

      available = LicenseAssignmentService.available_licenses_for_product(account, product1)
      expect(available).to eq(7)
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
        product_ids: [ product1.id, product2.id ],
        user_ids: [ user1.id, user2.id ]
      )

      expect(result[:success]).to be true
      expect(result[:errors]).to be_empty
      expect(LicenseAssignment.where(account: account, user: user1, product: product1).count).to eq(1)
      expect(LicenseAssignment.where(account: account, user: user1, product: product2).count).to eq(1)
      expect(LicenseAssignment.where(account: account, user: user2, product: product1).count).to eq(1)
      expect(LicenseAssignment.where(account: account, user: user2, product: product2).count).to eq(1)
    end

    it 'prevents assignment when licenses are insufficient' do
      subscription = Subscription.create!(
        account: account,
        product: product1,
        number_of_licenses: 1,
        issued_at: 1.month.ago,
        expires_at: 1.year.from_now
      )

      result = LicenseAssignmentService.bulk_assign(
        account: account,
        product_ids: [ product1.id ],
        user_ids: [ user1.id, user2.id ]
      )

      expect(result[:success]).to be false
      expect(result[:errors]).not_to be_empty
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

  describe '.bulk_unassign' do
    it 'successfully unassigns licenses for single product and user' do
      subscription = Subscription.create!(
        account: account,
        product: product1,
        number_of_licenses: 10,
        issued_at: 1.month.ago,
        expires_at: 1.year.from_now
      )

      assignment = LicenseAssignment.create!(
        account: account,
        user: user1,
        product: product1
      )

      result = LicenseAssignmentService.bulk_unassign(
        account: account,
        product_ids: [ product1.id ],
        user_ids: [ user1.id ]
      )

      expect(result[:success]).to be true
      expect(result[:errors]).to be_empty
      expect(result[:count]).to eq(1)
      expect(LicenseAssignment.exists?(assignment.id)).to be false
    end

    it 'successfully unassigns licenses for multiple products and users' do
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

      assignment1 = LicenseAssignment.create!(account: account, user: user1, product: product1)
      assignment2 = LicenseAssignment.create!(account: account, user: user2, product: product1)
      assignment3 = LicenseAssignment.create!(account: account, user: user1, product: product2)

      result = LicenseAssignmentService.bulk_unassign(
        account: account,
        product_ids: [ product1.id, product2.id ],
        user_ids: [ user1.id, user2.id ]
      )

      expect(result[:success]).to be true
      expect(result[:errors]).to be_empty
      expect(result[:count]).to eq(3)
    end

    it 'returns error when no matching assignments found' do
      subscription = Subscription.create!(
        account: account,
        product: product1,
        number_of_licenses: 10,
        issued_at: 1.month.ago,
        expires_at: 1.year.from_now
      )

      result = LicenseAssignmentService.bulk_unassign(
        account: account,
        product_ids: [ product1.id ],
        user_ids: [ user1.id ]
      )

      expect(result[:success]).to be false
      expect(result[:errors]).to include('No matching license assignments found')
    end
  end

  describe '.products_with_license_info' do
    it 'returns products with license information' do
      subscription = Subscription.create!(
        account: account,
        product: product1,
        number_of_licenses: 10,
        issued_at: 1.month.ago,
        expires_at: 1.year.from_now
      )

      LicenseAssignment.create!(account: account, user: user1, product: product1)

      result = LicenseAssignmentService.products_with_license_info(account)

      expect(result).to be_an(Array)
      product1_info = result.find { |product_info| product_info[:product].id == product1.id }
      expect(product1_info).to be_present
      expect(product1_info[:total]).to eq(10)
      expect(product1_info[:used]).to eq(1)
      expect(product1_info[:available]).to eq(9)
    end

    it 'only returns products with active subscriptions by default' do
      Subscription.create!(
        account: account,
        product: product1,
        number_of_licenses: 10,
        issued_at: 1.month.ago,
        expires_at: 1.year.from_now
      )

      result = LicenseAssignmentService.products_with_license_info(account)

      product_ids = result.map { |product_info| product_info[:product].id }
      expect(product_ids).to include(product1.id)
      expect(product_ids).not_to include(product2.id)
    end
  end

  describe '.users_with_active_products' do
    it 'returns hash mapping user_id to active products' do
      subscription = Subscription.create!(
        account: account,
        product: product1,
        number_of_licenses: 10,
        issued_at: 1.month.ago,
        expires_at: 1.year.from_now
      )

      LicenseAssignment.create!(account: account, user: user1, product: product1)

      result = LicenseAssignmentService.users_with_active_products(account)

      expect(result).to be_a(Hash)
      expect(result[user1.id]).to include(product1)
    end
  end
end
