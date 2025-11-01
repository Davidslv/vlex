require 'rails_helper'

RSpec.describe Product, type: :model do
  it 'has many subscriptions' do
    expect(Product.new).to respond_to(:subscriptions)
  end

  it 'has many license_assignments' do
    expect(Product.new).to respond_to(:license_assignments)
  end

  it 'validates presence of name' do
    product = Product.new
    expect(product).not_to be_valid
    expect(product.errors[:name]).to include("can't be blank")
  end
end
