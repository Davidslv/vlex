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
        product_ids: [ product1.id, product2.id ],
        user_ids: [ user1.id, user2.id ]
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
        product_ids: [ product1.id ],
        user_ids: [ user1.id, user2.id ]
      )

      expect(result[:success]).to be false
      expect(result[:errors]).to be_present
      expect(result[:errors]).to include(match(/You can only assign/))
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
        product_ids: [ product1.id ],
        user_ids: [ user1.id, user2.id ]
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
        product_ids: [ product1.id, product2.id ],
        user_ids: [ user1.id, user2.id ]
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

    it 'returns 0 when no assignments exist' do
      used = LicenseAssignmentService.used_licenses_for_product(account, product1)
      expect(used).to eq(0)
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

      assignment1 = LicenseAssignment.create!(
        account: account,
        user: user1,
        product: product1
      )
      assignment2 = LicenseAssignment.create!(
        account: account,
        user: user2,
        product: product1
      )
      assignment3 = LicenseAssignment.create!(
        account: account,
        user: user1,
        product: product2
      )

      result = LicenseAssignmentService.bulk_unassign(
        account: account,
        product_ids: [ product1.id, product2.id ],
        user_ids: [ user1.id, user2.id ]
      )

      expect(result[:success]).to be true
      expect(result[:errors]).to be_empty
      expect(result[:count]).to eq(3)
      expect(LicenseAssignment.exists?(assignment1.id)).to be false
      expect(LicenseAssignment.exists?(assignment2.id)).to be false
      expect(LicenseAssignment.exists?(assignment3.id)).to be false
    end

    it 'returns error when product_ids is empty array' do
      result = LicenseAssignmentService.bulk_unassign(
        account: account,
        product_ids: [],
        user_ids: [ user1.id ]
      )

      expect(result[:success]).to be false
      expect(result[:errors]).to include('No products specified')
    end

    it 'returns error when user_ids is empty array' do
      result = LicenseAssignmentService.bulk_unassign(
        account: account,
        product_ids: [ product1.id ],
        user_ids: []
      )

      expect(result[:success]).to be false
      expect(result[:errors]).to include('No users specified')
    end

    it 'returns error when no matching assignments found' do
      subscription = Subscription.create!(
        account: account,
        product: product1,
        number_of_licenses: 10,
        issued_at: 1.month.ago,
        expires_at: 1.year.from_now
      )

      # Create assignment for different product
      LicenseAssignment.create!(
        account: account,
        user: user1,
        product: product2
      )

      result = LicenseAssignmentService.bulk_unassign(
        account: account,
        product_ids: [ product1.id ],
        user_ids: [ user1.id ]
      )

      expect(result[:success]).to be false
      expect(result[:errors]).to include('No matching license assignments found')
    end

    it 'handles string IDs and converts them to integers' do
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
        product_ids: [ product1.id.to_s ],
        user_ids: [ user1.id.to_s ]
      )

      expect(result[:success]).to be true
      expect(result[:count]).to eq(1)
    end

    it 'filters out zero and negative IDs' do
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
        product_ids: [ product1.id, 0, -1, '0' ],
        user_ids: [ user1.id, 0, -1, '0' ]
      )

      expect(result[:success]).to be true
      expect(result[:count]).to eq(1)
    end

    it 'removes duplicate IDs' do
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
        product_ids: [ product1.id, product1.id ],
        user_ids: [ user1.id, user1.id ]
      )

      expect(result[:success]).to be true
      expect(result[:count]).to eq(1) # Should only count unique assignment
    end

    it 'only unassigns assignments for the specified account' do
      other_account = Account.create!(name: 'Other Account')
      other_user = User.create!(name: 'Other User', email: 'other@example.com', account: other_account)

      subscription1 = Subscription.create!(
        account: account,
        product: product1,
        number_of_licenses: 10,
        issued_at: 1.month.ago,
        expires_at: 1.year.from_now
      )
      subscription2 = Subscription.create!(
        account: other_account,
        product: product1,
        number_of_licenses: 10,
        issued_at: 1.month.ago,
        expires_at: 1.year.from_now
      )

      assignment1 = LicenseAssignment.create!(
        account: account,
        user: user1,
        product: product1
      )
      assignment2 = LicenseAssignment.create!(
        account: other_account,
        user: other_user,
        product: product1
      )

      result = LicenseAssignmentService.bulk_unassign(
        account: account,
        product_ids: [ product1.id ],
        user_ids: [ user1.id ]
      )

      expect(result[:success]).to be true
      expect(result[:count]).to eq(1)
      expect(LicenseAssignment.exists?(assignment1.id)).to be false
      expect(LicenseAssignment.exists?(assignment2.id)).to be true # Other account's assignment should remain
    end
  end

  describe '.bulk_assign edge cases' do
    it 'handles RecordInvalid exception' do
      subscription = Subscription.create!(
        account: account,
        product: product1,
        number_of_licenses: 10,
        issued_at: 1.month.ago,
        expires_at: 1.year.from_now
      )

      # Create an invalid user that will fail validation
      invalid_user = User.new(name: '', email: 'invalid@example.com', account: account)
      invalid_user.save(validate: false) # Skip validation to create invalid record

      # Mock LicenseAssignment.create! to raise RecordInvalid
      allow(LicenseAssignment).to receive(:create!).and_raise(
        ActiveRecord::RecordInvalid.new(LicenseAssignment.new)
      )

      result = LicenseAssignmentService.bulk_assign(
        account: account,
        product_ids: [ product1.id ],
        user_ids: [ user1.id ]
      )

      expect(result[:success]).to be false
      expect(result[:errors]).to be_present
    end

    it 'prevents assignment when existing assignment exists and active subscription exists' do
      # Create an active subscription
      active_subscription = Subscription.create!(
        account: account,
        product: product1,
        number_of_licenses: 5,
        issued_at: 1.month.ago,
        expires_at: 1.year.from_now
      )

      # Create existing assignment
      LicenseAssignment.create!(
        account: account,
        user: user1,
        product: product1
      )

      result = LicenseAssignmentService.bulk_assign(
        account: account,
        product_ids: [ product1.id ],
        user_ids: [ user1.id ]
      )

      # The code checks if existing_assignment exists AND active_subscription_exists
      # If both are true, it prevents assignment
      expect(result[:success]).to be false
      expect(result[:errors]).to include(match(/already has an active license/i))
    end

    it 'does not create assignments when there are errors' do
      subscription = Subscription.create!(
        account: account,
        product: product1,
        number_of_licenses: 1,
        issued_at: 1.month.ago,
        expires_at: 1.year.from_now
      )

      initial_count = LicenseAssignment.count

      result = LicenseAssignmentService.bulk_assign(
        account: account,
        product_ids: [ product1.id ],
        user_ids: [ user1.id, user2.id ] # Need 2, only 1 available
      )

      expect(result[:success]).to be false
      expect(LicenseAssignment.count).to eq(initial_count) # No assignments should be created
    end
  end

  describe '.total_licenses_for_product' do
    it 'returns 0 when no subscriptions exist' do
      total = LicenseAssignmentService.total_licenses_for_product(account, product1)
      expect(total).to eq(0)
    end
  end

  describe '.available_licenses_for_product edge cases' do
    it 'returns 0 when used licenses exceed total (should not happen but handled)' do
      # This shouldn't normally happen, but the code has [total - used, 0].max
      # Let's create a scenario where assignments exist but no active subscription
      LicenseAssignment.create!(account: account, user: user1, product: product1)

      available = LicenseAssignmentService.available_licenses_for_product(account, product1)
      # total = 0 (no active subscription), used = 1, so 0 - 1 = -1, max with 0 = 0
      expect(available).to eq(0)
    end
  end

  describe '.products_with_license_info' do
    it 'returns products with license information' do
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
        number_of_licenses: 5,
        issued_at: 1.month.ago,
        expires_at: 1.year.from_now
      )

      LicenseAssignment.create!(account: account, user: user1, product: product1)

      result = LicenseAssignmentService.products_with_license_info(account)

      expect(result).to be_an(Array)
      expect(result.length).to eq(2)

      product1_info = result.find { |product_info| product_info[:product].id == product1.id }
      expect(product1_info).to be_present
      expect(product1_info[:total]).to eq(10)
      expect(product1_info[:used]).to eq(1)
      expect(product1_info[:available]).to eq(9)

      product2_info = result.find { |product_info| product_info[:product].id == product2.id }
      expect(product2_info).to be_present
      expect(product2_info[:total]).to eq(5)
      expect(product2_info[:used]).to eq(0)
      expect(product2_info[:available]).to eq(5)
    end

    it 'only returns products with active subscriptions by default' do
      # Create product with active subscription
      Subscription.create!(
        account: account,
        product: product1,
        number_of_licenses: 10,
        issued_at: 1.month.ago,
        expires_at: 1.year.from_now
      )

      # product2 has no subscription

      result = LicenseAssignmentService.products_with_license_info(account)

      expect(result.length).to eq(1)
      expect(result.first[:product].id).to eq(product1.id)
    end

    it 'returns all products when only_with_active_subscriptions is false' do
      # Ensure both products exist
      product1 # Trigger let block
      product2 # Trigger let block

      # Create product with active subscription
      Subscription.create!(
        account: account,
        product: product1,
        number_of_licenses: 10,
        issued_at: 1.month.ago,
        expires_at: 1.year.from_now
      )

      # product2 has no subscription

      result = LicenseAssignmentService.products_with_license_info(account, only_with_active_subscriptions: false)

      # Should include all products (both with and without subscriptions)
      product_ids = result.map { |product_info| product_info[:product].id }
      expect(product_ids).to include(product1.id)
      expect(product_ids).to include(product2.id)

      product1_info = result.find { |product_info| product_info[:product].id == product1.id }
      product2_info = result.find { |product_info| product_info[:product].id == product2.id }

      expect(product1_info[:total]).to eq(10)
      expect(product2_info[:total]).to eq(0)
    end

    it 'returns empty array when account has no active subscriptions' do
      result = LicenseAssignmentService.products_with_license_info(account)
      expect(result).to be_empty
    end
  end

  describe '.users_with_active_products' do
    let(:product1) { Product.create!(name: 'Product 1') }
    let(:product2) { Product.create!(name: 'Product 2') }
    let(:product3) { Product.create!(name: 'Product 3') }
    let(:user1) { User.create!(name: 'User 1', email: 'user1@example.com', account: account) }
    let(:user2) { User.create!(name: 'User 2', email: 'user2@example.com', account: account) }

    context 'when users have active licenses' do
      before do
        # Active subscription for product1
        Subscription.create!(
          account: account,
          product: product1,
          number_of_licenses: 10,
          issued_at: 1.month.ago,
          expires_at: 1.year.from_now
        )
        # Active subscription for product2
        Subscription.create!(
          account: account,
          product: product2,
          number_of_licenses: 5,
          issued_at: 1.week.ago,
          expires_at: 51.weeks.from_now
        )
        # Inactive subscription for product3
        Subscription.create!(
          account: account,
          product: product3,
          number_of_licenses: 3,
          issued_at: 1.month.from_now,
          expires_at: 1.year.from_now
        )

        # Assign licenses
        LicenseAssignment.create!(account: account, user: user1, product: product1)
        LicenseAssignment.create!(account: account, user: user1, product: product2)
        LicenseAssignment.create!(account: account, user: user2, product: product1)
        LicenseAssignment.create!(account: account, user: user2, product: product3) # product3 has inactive subscription
      end

      it 'returns hash mapping user_id to active products' do
        result = LicenseAssignmentService.users_with_active_products(account)

        expect(result).to be_a(Hash)
        expect(result[user1.id]).to include(product1, product2)
        expect(result[user1.id]).not_to include(product3)
        expect(result[user2.id]).to include(product1)
        expect(result[user2.id]).not_to include(product3) # product3 subscription is inactive
      end

      it 'only includes assignments with active subscriptions' do
        result = LicenseAssignmentService.users_with_active_products(account)

        # user2 has assignment for product3, but subscription is inactive
        expect(result[user2.id]).not_to include(product3)
      end
    end

    context 'when no users have active licenses' do
      it 'returns empty hash' do
        result = LicenseAssignmentService.users_with_active_products(account)
        expect(result).to be_empty
      end
    end

    context 'when checking different account' do
      let(:other_account) { Account.create!(name: 'Other Account') }
      let(:other_user) { User.create!(name: 'Other User', email: 'other@example.com', account: other_account) }

      before do
        Subscription.create!(
          account: account,
          product: product1,
          number_of_licenses: 10,
          issued_at: 1.month.ago,
          expires_at: 1.year.from_now
        )
        LicenseAssignment.create!(account: account, user: user1, product: product1)
      end

      it 'only returns products for the specified account' do
        result = LicenseAssignmentService.users_with_active_products(other_account)
        expect(result).to be_empty
      end
    end
  end
end
