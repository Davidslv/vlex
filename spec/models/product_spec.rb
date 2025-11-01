require 'rails_helper'

RSpec.describe Product, type: :model do
  describe 'validations' do
    it 'requires a name' do
      product = Product.new(description: 'A software product')
      expect(product).not_to be_valid
      expect(product.errors[:name]).to include("can't be blank")
    end
  end

  describe 'associations' do
    it 'has many subscriptions' do
      product = Product.create!(name: 'Test Product')
      expect(product).to respond_to(:subscriptions)
    end

    it 'has many license_assignments' do
      product = Product.create!(name: 'Test Product')
      expect(product).to respond_to(:license_assignments)
    end
  end
end
