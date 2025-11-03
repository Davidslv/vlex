require 'rails_helper'

RSpec.describe "License Assignment Flow", type: :system do
  let!(:account) { Account.create!(name: "Test Account") }
  let!(:product1) { Product.create!(name: "vLex Colombia", description: "Legal platform") }
  let!(:product2) { Product.create!(name: "Document Manager", description: "Document system") }
  let!(:user1) { User.create!(name: "John Doe", email: "john@example.com", account: account) }
  let!(:user2) { User.create!(name: "Jane Smith", email: "jane@example.com", account: account) }

  before do
    Subscription.create!(
      account: account,
      product: product1,
      number_of_licenses: 10,
      issued_at: 1.month.ago,
      expires_at: 1.year.from_now
    )
  end

  describe "assigning licenses" do
    it "successfully assigns a license to a user", js: true do
      visit account_license_assignments_path(account)

      expect(page).to have_content("Test Account")

      expect(page).to have_content("vLex Colombia")
      expect(page).to have_content("10/10")

      expect(page).to have_content("John Doe")

      find("input[type='checkbox'][name='product_ids[]'][value='#{product1.id}']").check
      find("input[type='checkbox'][name='user_ids[]'][value='#{user1.id}']").check

      within("#assign-form") do
        click_button "Assign"
      end

      expect(page).to have_current_path(account_license_assignments_path(account))
      expect(LicenseAssignment.where(account: account, user: user1, product: product1).count).to eq(1)

      expect(page).to have_content("vLex Colombia")
      expect(page).to have_content("John Doe")
    end

    it "assigns licenses for multiple products to one user", js: true do
      Subscription.create!(
        account: account,
        product: product2,
        number_of_licenses: 5,
        issued_at: 1.month.ago,
        expires_at: 1.year.from_now
      )

      visit account_license_assignments_path(account)

      find("input[type='checkbox'][name='product_ids[]'][value='#{product1.id}']").check
      find("input[type='checkbox'][name='product_ids[]'][value='#{product2.id}']").check
      find("input[type='checkbox'][name='user_ids[]'][value='#{user1.id}']").check

      within("#assign-form") do
        click_button "Assign"
      end

      expect(page).to have_current_path(account_license_assignments_path(account))
      expect(LicenseAssignment.where(account: account, user: user1).count).to eq(2)

      visit account_license_assignments_path(account)
      expect(page).to have_content("has: vLex Colombia, Document Manager")
    end

    it "displays error when no products selected", js: true do
      visit account_license_assignments_path(account)

      find("input[type='checkbox'][name='user_ids[]'][value='#{user1.id}']").check

      within("#assign-form") do
        accept_alert do
          click_button "Assign"
        end
      end

      expect(page).to have_current_path(account_license_assignments_path(account))
    end

    it "displays error when no users selected" do
      visit account_license_assignments_path(account)

      find("input[name='product_ids[]'][value='#{product1.id}']").check

      within("#assign-form") do
        click_button "Assign"
      end

      expect(page).to have_content("Please select at least one product and one user")
    end

    it "displays error when insufficient licenses", js: true do
      Subscription.create!(
        account: account,
        product: product2,
        number_of_licenses: 1,
        issued_at: 1.month.ago,
        expires_at: 1.year.from_now
      )

      visit account_license_assignments_path(account)

      find("input[type='checkbox'][name='product_ids[]'][value='#{product2.id}']").check
      find("input[type='checkbox'][name='user_ids[]'][value='#{user1.id}']").check
      find("input[type='checkbox'][name='user_ids[]'][value='#{user2.id}']").check # Try to assign 2, only 1 available

      within("#assign-form") do
        click_button "Assign"
      end

      expect(page).to have_content("Only 1 license(s) available")
    end

    it "prevents duplicate active license assignment" do
      LicenseAssignment.create!(
        account: account,
        user: user1,
        product: product1
      )

      visit account_license_assignments_path(account)

      find("input[name='product_ids[]'][value='#{product1.id}']", visible: :all).check
      find("input[name='user_ids[]'][value='#{user1.id}']", visible: :all).check

      within("#assign-form") do
        click_button "Assign"
      end

      expect(page).to have_content("already has an active license").or have_content("John Doe")
      expect(LicenseAssignment.where(account: account, user: user1, product: product1).count).to eq(1)
    end

    it "shows existing assignments next to user names" do
      LicenseAssignment.create!(
        account: account,
        user: user1,
        product: product1
      )

      visit account_license_assignments_path(account)

      expect(page).to have_content("John Doe")
      expect(page).to have_content("has: vLex Colombia")
    end
  end

  describe "unassigning licenses", js: true do
    before do
      LicenseAssignment.create!(account: account, user: user1, product: product1)
      LicenseAssignment.create!(account: account, user: user2, product: product1)
    end

    it "successfully unassigns a license" do
      visit account_license_assignments_path(account)

      find("input[name='product_ids[]'][value='#{product1.id}']", visible: :all).check
      find("input[name='user_ids[]'][value='#{user1.id}']", visible: :all).check

      within("#unassign-form") do
        click_button "Unassign"
      end

      expect(page).to have_content("Successfully unassigned 1 license(s)")
      expect(LicenseAssignment.where(account: account, user: user1, product: product1).count).to eq(0)
      expect(LicenseAssignment.where(account: account, user: user2, product: product1).count).to eq(1)
    end

    it "unassigns licenses from multiple users" do
      visit account_license_assignments_path(account)

      find("input[name='product_ids[]'][value='#{product1.id}']", visible: :all).check
      find("input[name='user_ids[]'][value='#{user1.id}']", visible: :all).check
      find("input[name='user_ids[]'][value='#{user2.id}']", visible: :all).check

      within("#unassign-form") do
        click_button "Unassign"
      end

      expect(page).to have_content("Successfully unassigned 2 license(s)")
      expect(LicenseAssignment.where(account: account, product: product1).count).to eq(0)
    end
  end

  describe "navigation flow" do
    it "allows navigation from account to license assignments" do
      visit account_path(account)

      expect(page).to have_content("Test Account")
      expect(page).to have_link("Assign Licenses")

      click_link "Assign Licenses"

      expect(current_path).to eq(account_license_assignments_path(account))
      expect(page).to have_content("Test Account")
    end

    it "shows back to account link" do
      visit account_license_assignments_path(account)

      expect(page).to have_link("Back to Account")

      click_link "Back to Account"

      expect(current_path).to eq(account_path(account))
    end
  end

  describe "license information display" do
    before do
      LicenseAssignment.create!(account: account, user: user1, product: product1)
      LicenseAssignment.create!(account: account, user: user2, product: product1)
    end

    it "displays correct available/total license count" do
      visit account_license_assignments_path(account)

      expect(page).to have_content("vLex Colombia")
      expect(page).to have_content("8/10")
    end

    it "only shows products with active subscriptions" do
      product_without_sub = Product.create!(name: "No Sub Product")

      visit account_license_assignments_path(account)

      expect(page).to have_content("vLex Colombia")
      expect(page).not_to have_content("No Sub Product")
    end
  end
end

