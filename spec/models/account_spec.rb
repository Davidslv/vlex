require 'rails_helper'

RSpec.describe Account, type: :model do
  describe 'validations' do
    it 'requires a name' do
      account = Account.new
      expect(account).not_to be_valid
      expect(account.errors[:name]).to include("can't be blank")
    end
  end

  describe 'associations' do
    it 'has many users' do
      account = Account.create!(name: 'Test Account')
      expect(account).to respond_to(:users)
    end

    it 'has many subscriptions' do
      account = Account.create!(name: 'Test Account')
      expect(account).to respond_to(:subscriptions)
    end

    it 'has many license_assignments' do
      account = Account.create!(name: 'Test Account')
      expect(account).to respond_to(:license_assignments)
    end
  end
end

