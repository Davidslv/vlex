require 'rails_helper'

RSpec.describe "Account Management Flow", type: :system do
  describe "creating an account" do
    it "allows creating a new account and redirects to account details" do
      visit accounts_path

      click_link "New Account"

      fill_in "Name", with: "Acme Corporation"
      click_button "Create Account"

      account = Account.last
      expect(current_path).to eq(account_path(account))
      expect(page).to have_content("Acme Corporation")
    end

    it "displays validation errors for empty name" do
      visit new_account_path

      click_button "Create Account"

      expect(page).to have_content("error")
      expect(page).to have_content("Name can't be blank")
      expect(Account.count).to eq(0)
    end

    it "allows editing an account" do
      account = Account.create!(name: "Old Name")

      visit account_path(account)
      click_link "Edit"

      fill_in "Name", with: "New Name"
      click_button "Update Account"

      expect(current_path).to eq(account_path(account))
      expect(page).to have_content("New Name")
      account.reload
      expect(account.name).to eq("New Name")
    end
  end

  describe "account navigation" do
    let(:account) { Account.create!(name: "Test Account") }

    it "allows navigating to manage users" do
      visit account_path(account)

      click_link "Manage Users"

      expect(current_path).to eq(account_users_path(account))
      expect(page).to have_content("Users for Test Account")
    end

    it "allows navigating to manage subscriptions" do
      visit account_path(account)

      click_link "Manage Subscriptions"

      expect(current_path).to eq(account_subscriptions_path(account))
      expect(page).to have_content("Subscriptions for Test Account")
    end

    it "allows navigating to assign licenses" do
      visit account_path(account)

      click_link "Assign Licenses"

      expect(current_path).to eq(account_license_assignments_path(account))
      expect(page).to have_content("Test Account")
    end
  end
end

