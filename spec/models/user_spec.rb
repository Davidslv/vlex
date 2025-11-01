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
end

