require 'rails_helper'

RSpec.describe Account, type: :model do
  it 'requires a name' do
    expect(Account.new).not_to be_valid
  end

  it 'has many users' do
    account = Account.create!(name: 'Test Account')
    expect(account).to respond_to(:users)
  end

  it 'has many subscriptions' do
    account = Account.create!(name: 'Test Account')
    expect(account).to respond_to(:subscriptions)
  end
end
