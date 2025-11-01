# This file should ensure the existence of records required to run the application in every environment (production,
# development, test). The code here should be idempotent so that it can be executed at any point in every environment.
# The data can then be loaded with the bin/rails db:seed command (or created alongside the database with db:setup).
#
# Example:
#
#   ["Action", "Comedy", "Drama", "Horror"].each do |genre_name|
#     MovieGenre.find_or_create_by!(name: genre_name)
#   end

puts "🌱 Seeding database..."

# Create Accounts
puts "  Creating accounts..."
accounts = [
  { name: "Acme Corporation" },
  { name: "TechStart Inc" },
  { name: "Global Solutions Ltd" }
].map do |attrs|
  Account.find_or_create_by!(name: attrs[:name])
end

# Create Products
puts "  Creating products..."
products = [
  { name: "vLex Colombia", description: "Legal research platform for Colombia" },
  { name: "vLex Costa Rica", description: "Legal research platform for Costa Rica" },
  { name: "vLex Mexico", description: "Legal research platform for Mexico" },
  { name: "Document Manager Pro", description: "Enterprise document management system" },
  { name: "Contract Analyzer", description: "AI-powered contract analysis tool" }
].map do |attrs|
  Product.find_or_create_by!(name: attrs[:name]) do |product|
    product.description = attrs[:description]
  end
end

# Create Users for each Account
puts "  Creating users..."
users_data = [
  { account_name: "Acme Corporation", email: "john.doe@acme.com", name: "John Doe" },
  { account_name: "Acme Corporation", email: "jane.smith@acme.com", name: "Jane Smith" },
  { account_name: "Acme Corporation", email: "bob.wilson@acme.com", name: "Bob Wilson" },
  { account_name: "TechStart Inc", email: "alice.johnson@techstart.com", name: "Alice Johnson" },
  { account_name: "TechStart Inc", email: "charlie.brown@techstart.com", name: "Charlie Brown" },
  { account_name: "Global Solutions Ltd", email: "diana.prince@globalsolutions.com", name: "Diana Prince" },
  { account_name: "Global Solutions Ltd", email: "peter.parker@globalsolutions.com", name: "Peter Parker" },
  { account_name: "Global Solutions Ltd", email: "mary.watson@globalsolutions.com", name: "Mary Watson" }
]

users_data.each do |user_data|
  account = Account.find_by!(name: user_data[:account_name])
  User.find_or_create_by!(email: user_data[:email]) do |user|
    user.name = user_data[:name]
    user.account = account
  end
end

# Create Subscriptions (active subscriptions - issued in past, expires in future)
puts "  Creating subscriptions..."
subscriptions_data = [
  {
    account_name: "Acme Corporation",
    product_name: "vLex Colombia",
    number_of_licenses: 10,
    issued_at: 1.month.ago,
    expires_at: 11.months.from_now
  },
  {
    account_name: "Acme Corporation",
    product_name: "vLex Costa Rica",
    number_of_licenses: 5,
    issued_at: 2.weeks.ago,
    expires_at: 50.weeks.from_now
  },
  {
    account_name: "Acme Corporation",
    product_name: "Document Manager Pro",
    number_of_licenses: 25,
    issued_at: 3.months.ago,
    expires_at: 9.months.from_now
  },
  {
    account_name: "TechStart Inc",
    product_name: "vLex Mexico",
    number_of_licenses: 15,
    issued_at: 1.week.ago,
    expires_at: 51.weeks.from_now
  },
  {
    account_name: "TechStart Inc",
    product_name: "Contract Analyzer",
    number_of_licenses: 8,
    issued_at: 2.weeks.ago,
    expires_at: 50.weeks.from_now
  },
  {
    account_name: "Global Solutions Ltd",
    product_name: "vLex Colombia",
    number_of_licenses: 20,
    issued_at: 1.month.ago,
    expires_at: 11.months.from_now
  },
  {
    account_name: "Global Solutions Ltd",
    product_name: "Document Manager Pro",
    number_of_licenses: 50,
    issued_at: 2.months.ago,
    expires_at: 10.months.from_now
  },
  # Single license subscriptions for testing edge cases
  {
    account_name: "Acme Corporation",
    product_name: "vLex Mexico",
    number_of_licenses: 1,
    issued_at: 3.days.ago,
    expires_at: 11.months.from_now
  },
  {
    account_name: "Acme Corporation",
    product_name: "Contract Analyzer",
    number_of_licenses: 1,
    issued_at: 1.week.ago,
    expires_at: 51.weeks.from_now
  },
  {
    account_name: "TechStart Inc",
    product_name: "vLex Colombia",
    number_of_licenses: 1,
    issued_at: 5.days.ago,
    expires_at: 51.weeks.from_now
  },
  {
    account_name: "TechStart Inc",
    product_name: "vLex Costa Rica",
    number_of_licenses: 1,
    issued_at: 1.week.ago,
    expires_at: 51.weeks.from_now
  },
  {
    account_name: "TechStart Inc",
    product_name: "Document Manager Pro",
    number_of_licenses: 1,
    issued_at: 2.weeks.ago,
    expires_at: 50.weeks.from_now
  },
  {
    account_name: "Global Solutions Ltd",
    product_name: "vLex Mexico",
    number_of_licenses: 1,
    issued_at: 4.days.ago,
    expires_at: 51.weeks.from_now
  },
  {
    account_name: "Global Solutions Ltd",
    product_name: "vLex Costa Rica",
    number_of_licenses: 1,
    issued_at: 1.week.ago,
    expires_at: 51.weeks.from_now
  },
  {
    account_name: "Global Solutions Ltd",
    product_name: "Contract Analyzer",
    number_of_licenses: 1,
    issued_at: 6.days.ago,
    expires_at: 51.weeks.from_now
  }
]

subscriptions_data.each do |sub_data|
  account = Account.find_by!(name: sub_data[:account_name])
  product = Product.find_by!(name: sub_data[:product_name])

  Subscription.find_or_create_by!(
    account: account,
    product: product,
    issued_at: sub_data[:issued_at]
  ) do |subscription|
    subscription.number_of_licenses = sub_data[:number_of_licenses]
    subscription.expires_at = sub_data[:expires_at]
  end
end

puts "✅ Database seeded successfully!"
puts "   - #{Account.count} accounts"
puts "   - #{Product.count} products"
puts "   - #{User.count} users"
puts "   - #{Subscription.count} subscriptions"
