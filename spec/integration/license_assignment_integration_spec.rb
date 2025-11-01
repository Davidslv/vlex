require 'rails_helper'

RSpec.describe "License Assignment Integration", type: :request do
  let(:account) { Account.create!(name: "Integration Test Account") }
  let(:product) { Product.create!(name: "Test Product") }
  let(:user) { User.create!(name: "Test User", email: "test@example.com", account: account) }

  describe "complete license assignment workflow" do
    it "successfully completes full workflow: account → subscription → user → assignment" do
      # Step 1: Create account
      post "/accounts", params: { account: { name: "New Account" } }
      new_account = Account.last
      expect(response).to redirect_to(account_path(new_account))

      # Step 2: Create subscription
      post "/accounts/#{new_account.id}/subscriptions", params: {
        subscription: {
          product_id: product.id,
          number_of_licenses: 10,
          issued_at: 1.month.ago,
          expires_at: 1.year.from_now
        }
      }
      expect(response).to redirect_to(account_subscriptions_path(new_account))

      # Step 3: Create user
      post "/accounts/#{new_account.id}/users", params: {
        user: {
          name: "New User",
          email: "newuser@example.com"
        }
      }
      new_user = User.last
      expect(response).to redirect_to(account_users_path(new_account))

      # Step 4: Assign license
      post "/accounts/#{new_account.id}/license_assignments", params: {
        product_ids: [product.id],
        user_ids: [new_user.id]
      }
      expect(response).to redirect_to(account_license_assignments_path(new_account))

      # Verify assignment was created
      expect(LicenseAssignment.where(account: new_account, user: new_user, product: product).count).to eq(1)
    end

    it "handles error flow when insufficient licenses" do
      # Create subscription with only 1 license
      Subscription.create!(
        account: account,
        product: product,
        number_of_licenses: 1,
        issued_at: 1.month.ago,
        expires_at: 1.year.from_now
      )

      user2 = User.create!(name: "User 2", email: "user2@example.com", account: account)

      # Try to assign 2 users with only 1 license
      post "/accounts/#{account.id}/license_assignments", params: {
        product_ids: [product.id],
        user_ids: [user.id, user2.id]
      }

      expect(response).to redirect_to(account_license_assignments_path(account))
      # Check that no assignments were created
      expect(LicenseAssignment.where(account: account, product: product).count).to eq(0)
    end

    it "prevents duplicate assignments in same request" do
      Subscription.create!(
        account: account,
        product: product,
        number_of_licenses: 10,
        issued_at: 1.month.ago,
        expires_at: 1.year.from_now
      )

      # Create existing assignment
      LicenseAssignment.create!(account: account, user: user, product: product)

      # Try to assign again
      post "/accounts/#{account.id}/license_assignments", params: {
        product_ids: [product.id],
        user_ids: [user.id]
      }

      expect(response).to redirect_to(account_license_assignments_path(account))
      # Should still have only 1 assignment
      expect(LicenseAssignment.where(account: account, user: user, product: product).count).to eq(1)
    end

    it "handles bulk unassignment workflow" do
      Subscription.create!(
        account: account,
        product: product,
        number_of_licenses: 10,
        issued_at: 1.month.ago,
        expires_at: 1.year.from_now
      )

      user2 = User.create!(name: "User 2", email: "user2@example.com", account: account)

      # Create assignments
      LicenseAssignment.create!(account: account, user: user, product: product)
      LicenseAssignment.create!(account: account, user: user2, product: product)

      # Unassign both
      delete "/accounts/#{account.id}/license_assignments/bulk_destroy", params: {
        product_ids: [product.id],
        user_ids: [user.id, user2.id]
      }

      expect(response).to redirect_to(account_license_assignments_path(account))
      expect(LicenseAssignment.where(account: account, product: product).count).to eq(0)
    end
  end

  describe "data consistency" do
    it "maintains data integrity across cascade deletes" do
      Subscription.create!(
        account: account,
        product: product,
        number_of_licenses: 10,
        issued_at: 1.month.ago,
        expires_at: 1.year.from_now
      )

      assignment = LicenseAssignment.create!(account: account, user: user, product: product)

      # Delete account should cascade to assignments
      delete "/accounts/#{account.id}"

      expect(Account.find_by(id: account.id)).to be_nil
      expect(User.find_by(id: user.id)).to be_nil
      # Subscription should be deleted too (cascade delete)
      expect(Subscription.where(account_id: account.id).count).to eq(0)
      expect(LicenseAssignment.find_by(id: assignment.id)).to be_nil
    end

    it "calculates available licenses correctly after multiple operations" do
      Subscription.create!(
        account: account,
        product: product,
        number_of_licenses: 5,
        issued_at: 1.month.ago,
        expires_at: 1.year.from_now
      )

      user2 = User.create!(name: "User 2", email: "user2@example.com", account: account)

      # Assign 2 licenses
      post "/accounts/#{account.id}/license_assignments", params: {
        product_ids: [product.id],
        user_ids: [user.id, user2.id]
      }

      available = LicenseAssignmentService.available_licenses_for_product(account, product)
      expect(available).to eq(3) # 5 - 2 = 3

      # Unassign 1 license
      delete "/accounts/#{account.id}/license_assignments/bulk_destroy", params: {
        product_ids: [product.id],
        user_ids: [user.id]
      }

      available = LicenseAssignmentService.available_licenses_for_product(account, product)
      expect(available).to eq(4) # 5 - 1 = 4
    end
  end
end

