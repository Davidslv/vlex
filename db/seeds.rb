puts "🌱 Seeding database..."

# 5 Accounts
accounts = [
  { name: "Acme Corporation" },
  { name: "TechStart Inc" },
  { name: "Global Solutions Ltd" },
  { name: "Legal Services Group" },
  { name: "Enterprise Partners" }
].map { |attrs| Account.find_or_create_by!(name: attrs[:name]) }

# 5 Products
products = [
  { name: "vLex Colombia", description: "Legal research platform for Colombia" },
  { name: "vLex Costa Rica", description: "Legal research platform for Costa Rica" },
  { name: "Document Manager Pro", description: "Enterprise document management system" },
  { name: "Contract Analyzer", description: "AI-powered contract analysis tool" },
  { name: "Legal Case Tracker", description: "Track and manage legal cases efficiently" }
].map do |attrs|
  Product.find_or_create_by!(name: attrs[:name]) do |p|
    p.description = attrs[:description]
  end
end

# 5 Users (1 per account)
users_data = [
  { account_name: "Acme Corporation", email: "john.doe@acme.com", name: "John Doe" },
  { account_name: "TechStart Inc", email: "alice.johnson@techstart.com", name: "Alice Johnson" },
  { account_name: "Global Solutions Ltd", email: "diana.prince@globalsolutions.com", name: "Diana Prince" },
  { account_name: "Legal Services Group", email: "robert.taylor@legalgroup.com", name: "Robert Taylor" },
  { account_name: "Enterprise Partners", email: "patricia.martinez@enterprise.com", name: "Patricia Martinez" }
]

users_data.each do |data|
  account = Account.find_by!(name: data[:account_name])
  User.find_or_create_by!(email: data[:email]) do |u|
    u.name = data[:name]
    u.account = account
  end
end

# 5 Subscriptions
subscriptions_data = [
  {
    account_name: "Acme Corporation",
    product_name: "vLex Colombia",
    number_of_licenses: 10,
    issued_at: 1.month.ago,
    expires_at: 11.months.from_now
  },
  {
    account_name: "TechStart Inc",
    product_name: "Document Manager Pro",
    number_of_licenses: 5,
    issued_at: 2.weeks.ago,
    expires_at: 50.weeks.from_now
  },
  {
    account_name: "Global Solutions Ltd",
    product_name: "Contract Analyzer",
    number_of_licenses: 8,
    issued_at: 1.week.ago,
    expires_at: 51.weeks.from_now
  },
  {
    account_name: "Legal Services Group",
    product_name: "Legal Case Tracker",
    number_of_licenses: 15,
    issued_at: 3.weeks.ago,
    expires_at: 49.weeks.from_now
  },
  {
    account_name: "Enterprise Partners",
    product_name: "vLex Costa Rica",
    number_of_licenses: 12,
    issued_at: 1.month.ago,
    expires_at: 11.months.from_now
  }
]

subscriptions_data.each do |data|
  account = Account.find_by!(name: data[:account_name])
  product = Product.find_by!(name: data[:product_name])

  Subscription.find_or_create_by!(
    account: account,
    product: product,
    issued_at: data[:issued_at]
  ) do |s|
    s.number_of_licenses = data[:number_of_licenses]
    s.expires_at = data[:expires_at]
  end
end

puts "✅ Seeded: #{Account.count} accounts, #{Product.count} products, #{User.count} users, #{Subscription.count} subscriptions"
