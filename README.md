# License Management System

A Ruby on Rails application for managing software licenses, subscriptions, and user assignments across multiple accounts and products.

## Overview

The License Management System allows administrators to:
- Manage accounts and their associated users
- Create and manage products
- Set up subscriptions for accounts with specific license counts
- Assign and unassign licenses to users in bulk
- Track license availability and usage across products

## Features

### Core Functionality

- **Account Management**: Full CRUD for client organizations
- **Product Management**: Full CRUD for software offerings
- **User Management**: Full CRUD nested under accounts, email uniqueness enforced
- **Subscription Management**: Full CRUD linking accounts to products with license counts and expiration dates
- **License Assignment**: Bulk assign/unassign operations with availability validation

### Technical Features

- Full RESTful CRUD for all resources
- I18n support with English locale
- RSpec test suite with high coverage
- Service layer for business logic
- Tailwind CSS for styling

## Tech Stack

- **Ruby**: 3.4.7
- **Rails**: 8.0.4
- **Database**: SQLite3
- **Testing**: RSpec, FactoryBot, SimpleCov
- **Frontend**: Tailwind CSS, Stimulus, Turbo
- **I18n**: Rails Internationalization

## Prerequisites

Before you begin, ensure you have the following installed:

- Ruby 3.4.7 or compatible version
- Bundler gem
- SQLite3
- Node.js (for JavaScript assets)

## Installation

### 1. Clone the repository

```bash
git clone <repository-url>
cd license-management-system
```

### 2. Install Ruby dependencies

```bash
bundle install
```

### 3. Install JavaScript dependencies

```bash
bin/rails assets:precompile
```

Or use the dev server:

```bash
bin/dev
```

### 4. Set up the database

```bash
# Create database and run migrations
bin/rails db:create db:migrate

# Load seed data (optional but recommended for development)
bin/rails db:seed
```

Seed data includes 3 accounts, 5 products, 8 users, and 22 subscriptions with varying license counts.

## Running the Application

### Development Server

Start the Rails server:

```bash
bin/rails server
```

Or use the Procfile.dev for concurrent processes:

```bash
bin/dev
```

The application will be available at `http://localhost:3000`

### First Steps

1. Navigate to `http://localhost:3000` to view the accounts index
2. Create an account or load seed data: `bin/rails db:seed`
3. Navigate to an account to manage users, subscriptions, and license assignments

## Running Tests

### Run all tests

```bash
bundle exec rspec
```

### Run specific test files

```bash
# Run model tests
bundle exec rspec spec/models

# Run controller tests
bundle exec rspec spec/controllers

# Run service tests
bundle exec rspec spec/services

# Run a specific test file
bundle exec rspec spec/models/user_spec.rb
```

### Test coverage

Test coverage is tracked using SimpleCov. After running tests, view the coverage report:

```bash
open coverage/index.html
```

## Project Structure

```
app/
├── controllers/
│   ├── accounts_controller.rb
│   ├── products_controller.rb
│   ├── users_controller.rb
│   ├── subscriptions_controller.rb
│   └── license_assignments_controller.rb
├── models/
│   ├── account.rb
│   ├── product.rb
│   ├── user.rb
│   ├── subscription.rb
│   └── license_assignment.rb
├── services/
│   └── license_assignment_service.rb
└── views/

config/
├── locales/
│   └── en.yml
└── routes.rb

db/
├── migrate/
└── seeds.rb

spec/
├── models/
├── controllers/
├── services/
└── helpers/
```


## Key Functionality

### License Assignment Flow

1. Navigate to account detail page and click "Assign Licenses"
2. Select products (left column) and users (right column) using checkboxes
3. Click "Assign" or "Unassign" to perform bulk operations
4. System validates license availability and prevents duplicate assignments

### Business Rules

- **Accounts**: Name required; deletion cascades to all associated records
- **Products**: Name required; deletion cascades to subscriptions and assignments
- **Users**: Name and email required; email unique across all users; nested under accounts
- **Subscriptions**: All fields required; `expires_at` must be in future and after `issued_at`; `number_of_licenses` >= 0; only active subscriptions count toward license availability
- **License Assignments**: User must belong to account; prevents duplicate active assignments; validates available license count before assignment

### Service Layer

`LicenseAssignmentService` handles license calculations and bulk operations:

- `available_licenses_for_product(account, product)` - Calculates available licenses
- `total_licenses_for_product(account, product)` - Sums licenses from active subscriptions
- `used_licenses_for_product(account, product)` - Counts existing assignments
- `bulk_assign(account:, product_ids:, user_ids:)` - Bulk assignment with validation
- `bulk_unassign(account:, product_ids:, user_ids:)` - Bulk unassignment
- `products_with_license_info(account)` - Returns products with license metadata
- `users_with_active_products(account)` - Returns user-to-products mapping (optimized to avoid N+1)

## Internationalization

All user-facing strings are stored in `config/locales/en.yml`. The application uses Rails I18n for flash messages, form labels, button text, navigation items, and error messages.

## Development

### Database Reset

To reset the database and reload seeds:

```bash
bin/rails db:reset db:seed
```

### Code Quality

Run RuboCop for code style checking:

```bash
bundle exec rubocop
```

Run Brakeman for security scanning:

```bash
bundle exec brakeman
```

## Troubleshooting

- Database errors: `bin/rails db:drop db:create db:migrate db:seed`
- Tailwind CSS issues: `bin/rails tailwindcss:build`
- Test database: `RAILS_ENV=test bin/rails db:reset`

## Contributing

- Follow existing code style (RuboCop)
- Write tests for new features (target 100% coverage)
- Keep controllers thin - delegate business logic to services
- Use I18n for all user-facing strings
- Follow RESTful conventions

## License

[Specify your license here]

## Support

[Add support contact information here]
