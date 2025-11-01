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
accounts_data = [
  { name: "Acme Corporation" },
  { name: "TechStart Inc" },
  { name: "Global Solutions Ltd" },
  { name: "Example Inc" },
  { name: "Test Company" },
  { name: "Demo Corporation" },
  { name: "Legal Services Group" },
  { name: "Enterprise Partners" },
  { name: "Digital Innovations LLC" },
  { name: "Tech Ventures Ltd" },
  { name: "Cloud Solutions Inc" },
  { name: "Data Analytics Corp" },
  { name: "Software Solutions Group" },
  { name: "Business Intelligence Co" },
  { name: "Innovation Labs" },
  { name: "Startup Accelerator" },
  { name: "Consulting Partners" },
  { name: "Research & Development Inc" },
  { name: "Creative Technologies" },
  { name: "Strategic Solutions" },
  { name: "Advanced Systems Group" },
  { name: "Prime Technologies" },
  { name: "Mega Corp International" },
  { name: "Alpha Business Solutions" },
  { name: "Beta Tech Industries" },
  { name: "Gamma Systems LLC" },
  { name: "Delta Innovations" },
  { name: "Epsilon Enterprises" },
  { name: "Omega Consulting Group" },
  { name: "Future Tech Corp" },
  { name: "NextGen Solutions" },
  { name: "Innovative Partners" },
  { name: "Tech Excellence Inc" }
]

accounts = accounts_data.map do |attrs|
  Account.find_or_create_by!(name: attrs[:name])
end

# Create Products
puts "  Creating products..."
products_data = [
  { name: "vLex Colombia", description: "Legal research platform for Colombia" },
  { name: "vLex Costa Rica", description: "Legal research platform for Costa Rica" },
  { name: "vLex Mexico", description: "Legal research platform for Mexico" },
  { name: "vLex Argentina", description: "Legal research platform for Argentina" },
  { name: "vLex Brazil", description: "Legal research platform for Brazil" },
  { name: "vLex Chile", description: "Legal research platform for Chile" },
  { name: "Document Manager Pro", description: "Enterprise document management system" },
  { name: "Contract Analyzer", description: "AI-powered contract analysis tool" },
  { name: "Legal Case Tracker", description: "Track and manage legal cases efficiently" },
  { name: "Compliance Monitor", description: "Monitor regulatory compliance across jurisdictions" },
  { name: "Patent Search Engine", description: "Advanced patent search and analysis tool" },
  { name: "Legal Analytics Suite", description: "Comprehensive legal data analytics platform" },
  { name: "E-Discovery Platform", description: "Electronic discovery and document review system" },
  { name: "Billing Management System", description: "Time tracking and billing for legal professionals" },
  { name: "Client Portal Pro", description: "Secure client communication and document sharing" },
  { name: "Court Filing System", description: "Electronic court filing and case management" },
  { name: "Legal Research AI", description: "AI-powered legal research and citation finder" },
  { name: "Contract Lifecycle Manager", description: "End-to-end contract management solution" },
  { name: "Risk Assessment Tool", description: "Legal risk assessment and mitigation platform" },
  { name: "Regulatory Database", description: "Comprehensive regulatory information database" }
]

products = products_data.map do |attrs|
  Product.find_or_create_by!(name: attrs[:name]) do |product|
    product.description = attrs[:description]
  end
end

# Create Users for each Account
puts "  Creating users..."
users_data = [
  # Acme Corporation
  { account_name: "Acme Corporation", email: "john.doe@acme.com", name: "John Doe" },
  { account_name: "Acme Corporation", email: "jane.smith@acme.com", name: "Jane Smith" },
  { account_name: "Acme Corporation", email: "bob.wilson@acme.com", name: "Bob Wilson" },
  { account_name: "Acme Corporation", email: "sarah.jones@acme.com", name: "Sarah Jones" },
  { account_name: "Acme Corporation", email: "michael.brown@acme.com", name: "Michael Brown" },

  # TechStart Inc
  { account_name: "TechStart Inc", email: "alice.johnson@techstart.com", name: "Alice Johnson" },
  { account_name: "TechStart Inc", email: "charlie.brown@techstart.com", name: "Charlie Brown" },
  { account_name: "TechStart Inc", email: "david.miller@techstart.com", name: "David Miller" },
  { account_name: "TechStart Inc", email: "emily.davis@techstart.com", name: "Emily Davis" },

  # Global Solutions Ltd
  { account_name: "Global Solutions Ltd", email: "diana.prince@globalsolutions.com", name: "Diana Prince" },
  { account_name: "Global Solutions Ltd", email: "peter.parker@globalsolutions.com", name: "Peter Parker" },
  { account_name: "Global Solutions Ltd", email: "mary.watson@globalsolutions.com", name: "Mary Watson" },
  { account_name: "Global Solutions Ltd", email: "tony.stark@globalsolutions.com", name: "Tony Stark" },
  { account_name: "Global Solutions Ltd", email: "natasha.romanoff@globalsolutions.com", name: "Natasha Romanoff" },

  # Additional accounts - adding users to various companies
  { account_name: "Legal Services Group", email: "robert.taylor@legalgroup.com", name: "Robert Taylor" },
  { account_name: "Legal Services Group", email: "lisa.anderson@legalgroup.com", name: "Lisa Anderson" },
  { account_name: "Legal Services Group", email: "james.wilson@legalgroup.com", name: "James Wilson" },

  { account_name: "Enterprise Partners", email: "patricia.martinez@enterprise.com", name: "Patricia Martinez" },
  { account_name: "Enterprise Partners", email: "william.garcia@enterprise.com", name: "William Garcia" },

  { account_name: "Digital Innovations LLC", email: "jennifer.lee@digital.com", name: "Jennifer Lee" },
  { account_name: "Digital Innovations LLC", email: "richard.moore@digital.com", name: "Richard Moore" },
  { account_name: "Digital Innovations LLC", email: "susan.clark@digital.com", name: "Susan Clark" },

  { account_name: "Tech Ventures Ltd", email: "joseph.rodriguez@techventures.com", name: "Joseph Rodriguez" },
  { account_name: "Tech Ventures Ltd", email: "nancy.lewis@techventures.com", name: "Nancy Lewis" },

  { account_name: "Cloud Solutions Inc", email: "karen.walker@cloud.com", name: "Karen Walker" },
  { account_name: "Cloud Solutions Inc", email: "matthew.hall@cloud.com", name: "Matthew Hall" },
  { account_name: "Cloud Solutions Inc", email: "betty.allen@cloud.com", name: "Betty Allen" },

  { account_name: "Data Analytics Corp", email: "daniel.young@dataanalytics.com", name: "Daniel Young" },
  { account_name: "Data Analytics Corp", email: "helen.king@dataanalytics.com", name: "Helen King" },

  { account_name: "Software Solutions Group", email: "mark.wright@software.com", name: "Mark Wright" },
  { account_name: "Software Solutions Group", email: "sandra.scott@software.com", name: "Sandra Scott" },
  { account_name: "Software Solutions Group", email: "george.green@software.com", name: "George Green" },

  { account_name: "Business Intelligence Co", email: "kimberly.adams@bizintel.com", name: "Kimberly Adams" },
  { account_name: "Business Intelligence Co", email: "thomas.baker@bizintel.com", name: "Thomas Baker" },

  { account_name: "Innovation Labs", email: "debra.nelson@innovation.com", name: "Debra Nelson" },
  { account_name: "Innovation Labs", email: "christopher.hill@innovation.com", name: "Christopher Hill" },
  { account_name: "Innovation Labs", email: "sharon.ramirez@innovation.com", name: "Sharon Ramirez" },

  { account_name: "Startup Accelerator", email: "kevin.campbell@startup.com", name: "Kevin Campbell" },
  { account_name: "Startup Accelerator", email: "laura.mitchell@startup.com", name: "Laura Mitchell" },

  { account_name: "Consulting Partners", email: "roberto.roberts@consulting.com", name: "Roberto Roberts" },
  { account_name: "Consulting Partners", email: "michelle.turner@consulting.com", name: "Michelle Turner" },
  { account_name: "Consulting Partners", email: "andrew.phillips@consulting.com", name: "Andrew Phillips" },

  { account_name: "Research & Development Inc", email: "stephanie.campbell@rnd.com", name: "Stephanie Campbell" },
  { account_name: "Research & Development Inc", email: "raymond.parker@rnd.com", name: "Raymond Parker" },

  { account_name: "Creative Technologies", email: "cynthia.evans@creative.com", name: "Cynthia Evans" },
  { account_name: "Creative Technologies", email: "gregory.edwards@creative.com", name: "Gregory Edwards" },
  { account_name: "Creative Technologies", email: "kathleen.collins@creative.com", name: "Kathleen Collins" },

  { account_name: "Strategic Solutions", email: "brian.stewart@strategic.com", name: "Brian Stewart" },
  { account_name: "Strategic Solutions", email: "rachel.sanchez@strategic.com", name: "Rachel Sanchez" },

  { account_name: "Advanced Systems Group", email: "anthony.morris@advanced.com", name: "Anthony Morris" },
  { account_name: "Advanced Systems Group", email: "jessica.rogers@advanced.com", name: "Jessica Rogers" },
  { account_name: "Advanced Systems Group", email: "joshua.reed@advanced.com", name: "Joshua Reed" },

  { account_name: "Prime Technologies", email: "angela.cook@prime.com", name: "Angela Cook" },
  { account_name: "Prime Technologies", email: "kenneth.morgan@prime.com", name: "Kenneth Morgan" },

  { account_name: "Mega Corp International", email: "pamela.bell@megacorp.com", name: "Pamela Bell" },
  { account_name: "Mega Corp International", email: "scott.murphy@megacorp.com", name: "Scott Murphy" },
  { account_name: "Mega Corp International", email: "martha.rivera@megacorp.com", name: "Martha Rivera" },

  { account_name: "Alpha Business Solutions", email: "frank.cooper@alpha.com", name: "Frank Cooper" },
  { account_name: "Alpha Business Solutions", email: "virginia.richardson@alpha.com", name: "Virginia Richardson" },

  { account_name: "Beta Tech Industries", email: "victor.cox@beta.com", name: "Victor Cox" },
  { account_name: "Beta Tech Industries", email: "amanda.howard@beta.com", name: "Amanda Howard" },
  { account_name: "Beta Tech Industries", email: "jeffrey.ward@beta.com", name: "Jeffrey Ward" },

  { account_name: "Gamma Systems LLC", email: "melissa.torres@gammasys.com", name: "Melissa Torres" },
  { account_name: "Gamma Systems LLC", email: "ryan.peterson@gammasys.com", name: "Ryan Peterson" },

  { account_name: "Delta Innovations", email: "stephen.gray@delta.com", name: "Stephen Gray" },
  { account_name: "Delta Innovations", email: "nicole.ramirez@delta.com", name: "Nicole Ramirez" },

  { account_name: "Epsilon Enterprises", email: "larry.james@epsilon.com", name: "Larry James" },
  { account_name: "Epsilon Enterprises", email: "carol.watson@epsilon.com", name: "Carol Watson" },
  { account_name: "Epsilon Enterprises", email: "adam.brooks@epsilon.com", name: "Adam Brooks" },

  { account_name: "Omega Consulting Group", email: "kelly.kelly@omega.com", name: "Kelly Kelly" },
  { account_name: "Omega Consulting Group", email: "zachary.sanders@omega.com", name: "Zachary Sanders" },

  { account_name: "Future Tech Corp", email: "amanda.price@futuretech.com", name: "Amanda Price" },
  { account_name: "Future Tech Corp", email: "brandon.bennett@futuretech.com", name: "Brandon Bennett" },
  { account_name: "Future Tech Corp", email: "stephanie.wood@futuretech.com", name: "Stephanie Wood" },

  { account_name: "NextGen Solutions", email: "justin.barnes@nextgen.com", name: "Justin Barnes" },
  { account_name: "NextGen Solutions", email: "deborah.ross@nextgen.com", name: "Deborah Ross" },

  { account_name: "Innovative Partners", email: "samuel.henderson@innovative.com", name: "Samuel Henderson" },
  { account_name: "Innovative Partners", email: "rachel.coleman@innovative.com", name: "Rachel Coleman" },
  { account_name: "Innovative Partners", email: "jeremy.jenkins@innovative.com", name: "Jeremy Jenkins" },

  { account_name: "Tech Excellence Inc", email: "megan.perry@techexcellence.com", name: "Megan Perry" },
  { account_name: "Tech Excellence Inc", email: "tyler.powell@techexcellence.com", name: "Tyler Powell" }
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
  # Acme Corporation - Main subscriptions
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
    account_name: "Acme Corporation",
    product_name: "Contract Analyzer",
    number_of_licenses: 8,
    issued_at: 1.week.ago,
    expires_at: 51.weeks.from_now
  },

  # TechStart Inc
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
    account_name: "TechStart Inc",
    product_name: "Legal Research AI",
    number_of_licenses: 12,
    issued_at: 1.month.ago,
    expires_at: 11.months.from_now
  },

  # Global Solutions Ltd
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
  {
    account_name: "Global Solutions Ltd",
    product_name: "Legal Analytics Suite",
    number_of_licenses: 30,
    issued_at: 3.weeks.ago,
    expires_at: 49.weeks.from_now
  },

  # Legal Services Group
  {
    account_name: "Legal Services Group",
    product_name: "vLex Argentina",
    number_of_licenses: 18,
    issued_at: 2.weeks.ago,
    expires_at: 50.weeks.from_now
  },
  {
    account_name: "Legal Services Group",
    product_name: "E-Discovery Platform",
    number_of_licenses: 22,
    issued_at: 1.month.ago,
    expires_at: 11.months.from_now
  },

  # Enterprise Partners
  {
    account_name: "Enterprise Partners",
    product_name: "vLex Brazil",
    number_of_licenses: 35,
    issued_at: 3.weeks.ago,
    expires_at: 49.weeks.from_now
  },
  {
    account_name: "Enterprise Partners",
    product_name: "Billing Management System",
    number_of_licenses: 15,
    issued_at: 1.week.ago,
    expires_at: 51.weeks.from_now
  },

  # Digital Innovations LLC
  {
    account_name: "Digital Innovations LLC",
    product_name: "Client Portal Pro",
    number_of_licenses: 28,
    issued_at: 2.months.ago,
    expires_at: 10.months.from_now
  },
  {
    account_name: "Digital Innovations LLC",
    product_name: "Court Filing System",
    number_of_licenses: 12,
    issued_at: 3.weeks.ago,
    expires_at: 49.weeks.from_now
  },

  # Tech Ventures Ltd
  {
    account_name: "Tech Ventures Ltd",
    product_name: "Patent Search Engine",
    number_of_licenses: 20,
    issued_at: 1.month.ago,
    expires_at: 11.months.from_now
  },

  # Cloud Solutions Inc
  {
    account_name: "Cloud Solutions Inc",
    product_name: "Compliance Monitor",
    number_of_licenses: 40,
    issued_at: 2.weeks.ago,
    expires_at: 50.weeks.from_now
  },
  {
    account_name: "Cloud Solutions Inc",
    product_name: "Regulatory Database",
    number_of_licenses: 25,
    issued_at: 1.week.ago,
    expires_at: 51.weeks.from_now
  },

  # Data Analytics Corp
  {
    account_name: "Data Analytics Corp",
    product_name: "Legal Case Tracker",
    number_of_licenses: 32,
    issued_at: 3.months.ago,
    expires_at: 9.months.from_now
  },

  # Software Solutions Group
  {
    account_name: "Software Solutions Group",
    product_name: "Contract Lifecycle Manager",
    number_of_licenses: 45,
    issued_at: 2.months.ago,
    expires_at: 10.months.from_now
  },

  # Business Intelligence Co
  {
    account_name: "Business Intelligence Co",
    product_name: "Risk Assessment Tool",
    number_of_licenses: 28,
    issued_at: 1.month.ago,
    expires_at: 11.months.from_now
  },
  {
    account_name: "Business Intelligence Co",
    product_name: "vLex Chile",
    number_of_licenses: 16,
    issued_at: 2.weeks.ago,
    expires_at: 50.weeks.from_now
  },

  # Innovation Labs
  {
    account_name: "Innovation Labs",
    product_name: "Legal Research AI",
    number_of_licenses: 30,
    issued_at: 3.weeks.ago,
    expires_at: 49.weeks.from_now
  },

  # Startup Accelerator
  {
    account_name: "Startup Accelerator",
    product_name: "vLex Mexico",
    number_of_licenses: 14,
    issued_at: 1.week.ago,
    expires_at: 51.weeks.from_now
  },
  {
    account_name: "Startup Accelerator",
    product_name: "Document Manager Pro",
    number_of_licenses: 10,
    issued_at: 2.weeks.ago,
    expires_at: 50.weeks.from_now
  },

  # Consulting Partners
  {
    account_name: "Consulting Partners",
    product_name: "Contract Analyzer",
    number_of_licenses: 38,
    issued_at: 1.month.ago,
    expires_at: 11.months.from_now
  },

  # Research & Development Inc
  {
    account_name: "Research & Development Inc",
    product_name: "Patent Search Engine",
    number_of_licenses: 42,
    issued_at: 2.months.ago,
    expires_at: 10.months.from_now
  },
  {
    account_name: "Research & Development Inc",
    product_name: "Legal Analytics Suite",
    number_of_licenses: 26,
    issued_at: 3.weeks.ago,
    expires_at: 49.weeks.from_now
  },

  # Creative Technologies
  {
    account_name: "Creative Technologies",
    product_name: "E-Discovery Platform",
    number_of_licenses: 33,
    issued_at: 1.month.ago,
    expires_at: 11.months.from_now
  },

  # Strategic Solutions
  {
    account_name: "Strategic Solutions",
    product_name: "Billing Management System",
    number_of_licenses: 19,
    issued_at: 2.weeks.ago,
    expires_at: 50.weeks.from_now
  },
  {
    account_name: "Strategic Solutions",
    product_name: "Client Portal Pro",
    number_of_licenses: 24,
    issued_at: 1.week.ago,
    expires_at: 51.weeks.from_now
  },

  # Advanced Systems Group
  {
    account_name: "Advanced Systems Group",
    product_name: "Court Filing System",
    number_of_licenses: 37,
    issued_at: 3.months.ago,
    expires_at: 9.months.from_now
  },

  # Prime Technologies
  {
    account_name: "Prime Technologies",
    product_name: "Compliance Monitor",
    number_of_licenses: 29,
    issued_at: 2.months.ago,
    expires_at: 10.months.from_now
  },
  {
    account_name: "Prime Technologies",
    product_name: "Regulatory Database",
    number_of_licenses: 21,
    issued_at: 1.month.ago,
    expires_at: 11.months.from_now
  },

  # Mega Corp International
  {
    account_name: "Mega Corp International",
    product_name: "Legal Case Tracker",
    number_of_licenses: 55,
    issued_at: 3.weeks.ago,
    expires_at: 49.weeks.from_now
  },
  {
    account_name: "Mega Corp International",
    product_name: "Contract Lifecycle Manager",
    number_of_licenses: 48,
    issued_at: 2.weeks.ago,
    expires_at: 50.weeks.from_now
  },

  # Alpha Business Solutions
  {
    account_name: "Alpha Business Solutions",
    product_name: "Risk Assessment Tool",
    number_of_licenses: 31,
    issued_at: 1.week.ago,
    expires_at: 51.weeks.from_now
  },

  # Beta Tech Industries
  {
    account_name: "Beta Tech Industries",
    product_name: "vLex Colombia",
    number_of_licenses: 27,
    issued_at: 1.month.ago,
    expires_at: 11.months.from_now
  },
  {
    account_name: "Beta Tech Industries",
    product_name: "vLex Argentina",
    number_of_licenses: 23,
    issued_at: 2.weeks.ago,
    expires_at: 50.weeks.from_now
  },

  # Gamma Systems LLC
  {
    account_name: "Gamma Systems LLC",
    product_name: "vLex Brazil",
    number_of_licenses: 34,
    issued_at: 3.weeks.ago,
    expires_at: 49.weeks.from_now
  },

  # Delta Innovations
  {
    account_name: "Delta Innovations",
    product_name: "vLex Chile",
    number_of_licenses: 17,
    issued_at: 1.week.ago,
    expires_at: 51.weeks.from_now
  },
  {
    account_name: "Delta Innovations",
    product_name: "Document Manager Pro",
    number_of_licenses: 36,
    issued_at: 2.months.ago,
    expires_at: 10.months.from_now
  },

  # Epsilon Enterprises
  {
    account_name: "Epsilon Enterprises",
    product_name: "Contract Analyzer",
    number_of_licenses: 39,
    issued_at: 1.month.ago,
    expires_at: 11.months.from_now
  },

  # Omega Consulting Group
  {
    account_name: "Omega Consulting Group",
    product_name: "Legal Research AI",
    number_of_licenses: 41,
    issued_at: 3.weeks.ago,
    expires_at: 49.weeks.from_now
  },
  {
    account_name: "Omega Consulting Group",
    product_name: "E-Discovery Platform",
    number_of_licenses: 27,
    issued_at: 2.weeks.ago,
    expires_at: 50.weeks.from_now
  },

  # Future Tech Corp
  {
    account_name: "Future Tech Corp",
    product_name: "Billing Management System",
    number_of_licenses: 43,
    issued_at: 1.month.ago,
    expires_at: 11.months.from_now
  },

  # NextGen Solutions
  {
    account_name: "NextGen Solutions",
    product_name: "Client Portal Pro",
    number_of_licenses: 25,
    issued_at: 2.weeks.ago,
    expires_at: 50.weeks.from_now
  },
  {
    account_name: "NextGen Solutions",
    product_name: "Court Filing System",
    number_of_licenses: 18,
    issued_at: 1.week.ago,
    expires_at: 51.weeks.from_now
  },

  # Innovative Partners
  {
    account_name: "Innovative Partners",
    product_name: "Compliance Monitor",
    number_of_licenses: 46,
    issued_at: 3.months.ago,
    expires_at: 9.months.from_now
  },

  # Tech Excellence Inc
  {
    account_name: "Tech Excellence Inc",
    product_name: "Regulatory Database",
    number_of_licenses: 32,
    issued_at: 2.months.ago,
    expires_at: 10.months.from_now
  },
  {
    account_name: "Tech Excellence Inc",
    product_name: "Legal Case Tracker",
    number_of_licenses: 20,
    issued_at: 1.month.ago,
    expires_at: 11.months.from_now
  },

  # Single license subscriptions for testing edge cases (distributed across accounts)
  {
    account_name: "Acme Corporation",
    product_name: "vLex Mexico",
    number_of_licenses: 1,
    issued_at: 3.days.ago,
    expires_at: 11.months.from_now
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
    account_name: "Legal Services Group",
    product_name: "Contract Analyzer",
    number_of_licenses: 1,
    issued_at: 6.days.ago,
    expires_at: 51.weeks.from_now
  },
  {
    account_name: "Enterprise Partners",
    product_name: "Document Manager Pro",
    number_of_licenses: 1,
    issued_at: 2.days.ago,
    expires_at: 51.weeks.from_now
  },
  {
    account_name: "Digital Innovations LLC",
    product_name: "vLex Argentina",
    number_of_licenses: 1,
    issued_at: 7.days.ago,
    expires_at: 51.weeks.from_now
  },
  {
    account_name: "Cloud Solutions Inc",
    product_name: "Legal Research AI",
    number_of_licenses: 1,
    issued_at: 1.day.ago,
    expires_at: 51.weeks.from_now
  },
  {
    account_name: "Data Analytics Corp",
    product_name: "E-Discovery Platform",
    number_of_licenses: 1,
    issued_at: 3.days.ago,
    expires_at: 51.weeks.from_now
  },
  {
    account_name: "Software Solutions Group",
    product_name: "Billing Management System",
    number_of_licenses: 1,
    issued_at: 5.days.ago,
    expires_at: 51.weeks.from_now
  },
  {
    account_name: "Business Intelligence Co",
    product_name: "Client Portal Pro",
    number_of_licenses: 1,
    issued_at: 4.days.ago,
    expires_at: 51.weeks.from_now
  },
  {
    account_name: "Innovation Labs",
    product_name: "Court Filing System",
    number_of_licenses: 1,
    issued_at: 2.days.ago,
    expires_at: 51.weeks.from_now
  },
  {
    account_name: "Startup Accelerator",
    product_name: "Compliance Monitor",
    number_of_licenses: 1,
    issued_at: 6.days.ago,
    expires_at: 51.weeks.from_now
  },
  {
    account_name: "Consulting Partners",
    product_name: "Regulatory Database",
    number_of_licenses: 1,
    issued_at: 1.day.ago,
    expires_at: 51.weeks.from_now
  },
  {
    account_name: "Research & Development Inc",
    product_name: "Legal Case Tracker",
    number_of_licenses: 1,
    issued_at: 3.days.ago,
    expires_at: 51.weeks.from_now
  },
  {
    account_name: "Creative Technologies",
    product_name: "Contract Lifecycle Manager",
    number_of_licenses: 1,
    issued_at: 5.days.ago,
    expires_at: 51.weeks.from_now
  },
  {
    account_name: "Strategic Solutions",
    product_name: "Risk Assessment Tool",
    number_of_licenses: 1,
    issued_at: 4.days.ago,
    expires_at: 51.weeks.from_now
  },
  {
    account_name: "Advanced Systems Group",
    product_name: "vLex Chile",
    number_of_licenses: 1,
    issued_at: 2.days.ago,
    expires_at: 51.weeks.from_now
  },
  {
    account_name: "Prime Technologies",
    product_name: "Patent Search Engine",
    number_of_licenses: 1,
    issued_at: 7.days.ago,
    expires_at: 51.weeks.from_now
  },
  {
    account_name: "Mega Corp International",
    product_name: "Legal Analytics Suite",
    number_of_licenses: 1,
    issued_at: 1.day.ago,
    expires_at: 51.weeks.from_now
  },
  {
    account_name: "Alpha Business Solutions",
    product_name: "vLex Brazil",
    number_of_licenses: 1,
    issued_at: 6.days.ago,
    expires_at: 51.weeks.from_now
  },
  {
    account_name: "Beta Tech Industries",
    product_name: "E-Discovery Platform",
    number_of_licenses: 1,
    issued_at: 3.days.ago,
    expires_at: 51.weeks.from_now
  },
  {
    account_name: "Gamma Systems LLC",
    product_name: "Billing Management System",
    number_of_licenses: 1,
    issued_at: 5.days.ago,
    expires_at: 51.weeks.from_now
  },
  {
    account_name: "Delta Innovations",
    product_name: "Client Portal Pro",
    number_of_licenses: 1,
    issued_at: 2.days.ago,
    expires_at: 51.weeks.from_now
  },
  {
    account_name: "Epsilon Enterprises",
    product_name: "Court Filing System",
    number_of_licenses: 1,
    issued_at: 4.days.ago,
    expires_at: 51.weeks.from_now
  },
  {
    account_name: "Omega Consulting Group",
    product_name: "Compliance Monitor",
    number_of_licenses: 1,
    issued_at: 1.day.ago,
    expires_at: 51.weeks.from_now
  },
  {
    account_name: "Future Tech Corp",
    product_name: "Regulatory Database",
    number_of_licenses: 1,
    issued_at: 7.days.ago,
    expires_at: 51.weeks.from_now
  },
  {
    account_name: "NextGen Solutions",
    product_name: "Legal Case Tracker",
    number_of_licenses: 1,
    issued_at: 3.days.ago,
    expires_at: 51.weeks.from_now
  },
  {
    account_name: "Innovative Partners",
    product_name: "Contract Lifecycle Manager",
    number_of_licenses: 1,
    issued_at: 6.days.ago,
    expires_at: 51.weeks.from_now
  },
  {
    account_name: "Tech Excellence Inc",
    product_name: "Risk Assessment Tool",
    number_of_licenses: 1,
    issued_at: 2.days.ago,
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
