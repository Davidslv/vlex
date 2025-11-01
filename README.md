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

- **Account Management**: Create and view accounts (read-only after creation)
- **Product Management**: Create and view products (read-only after creation)
- **User Management**: Create and list users within accounts (no edit/delete)
- **Subscription Management**: Full CRUD operations for subscriptions linking accounts to products with:
  - Number of licenses
  - Issue date
  - Expiration date (must be in the future)
- **License Assignment**: Bulk assign/unassign licenses to multiple users for multiple products
  - Validates license availability
  - Prevents duplicate active license assignments
  - Custom three-column UI for easy selection

### Technical Features

- RESTful operations: Create and Read operations for accounts and products; Full CRUD for subscriptions
- Internationalization (I18n) support with English locale
- Comprehensive test coverage using RSpec
- Service layer architecture for business logic
- Modern UI built with Tailwind CSS
- Responsive design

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

The seed file creates:
- 3 sample accounts
- 5 products (vLex products and document management tools)
- 8 users across the accounts
- 22 subscriptions with varying license counts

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

1. Navigate to `http://localhost:3000` - you'll see the accounts index
2. Click "New Account" to create your first account
3. Navigate to an account and explore:
   - **Manage Users**: Add users to the account
   - **Manage Subscriptions**: Create subscriptions for products
   - **Assign Licenses**: Use the three-column interface to assign licenses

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
├── controllers/          # Application controllers
│   ├── accounts_controller.rb
│   ├── products_controller.rb
│   ├── users_controller.rb
│   ├── subscriptions_controller.rb
│   └── license_assignments_controller.rb
├── models/               # ActiveRecord models
│   ├── account.rb
│   ├── product.rb
│   ├── user.rb
│   ├── subscription.rb
│   └── license_assignment.rb
├── services/             # Business logic services
│   └── license_assignment_service.rb
└── views/                # ERB templates

config/
├── locales/
│   └── en.yml            # Internationalization strings
└── routes.rb             # Application routes

db/
├── migrate/              # Database migrations
└── seeds.rb              # Seed data

spec/                      # RSpec test files
├── models/
├── controllers/
└── services/
```

## Available Operations

### Resource Operations

| Resource | Index | Show | New | Create | Edit | Update | Destroy | Notes |
|----------|-------|------|-----|--------|------|--------|---------|-------|
| Accounts | ✅ | ✅ | ✅ | ✅ | ❌ | ❌ | ❌ | Read-only after creation |
| Products | ✅ | ✅ | ✅ | ✅ | ❌ | ❌ | ❌ | Read-only after creation |
| Users | ✅ | ❌ | ✅ | ✅ | ❌ | ❌ | ❌ | Nested under accounts |
| Subscriptions | ✅ | ❌ | ✅ | ✅ | ✅ | ✅ | ✅ | Full CRUD, nested under accounts |
| License Assignments | ✅ | ❌ | ❌ | ✅ | ❌ | ❌ | ✅* | Bulk operations only (*bulk_destroy) |

## Key Functionality

### License Assignment Flow

1. Navigate to an account's detail page
2. Click "Assign Licenses"
3. In the three-column interface:
   - **Left**: Select products (shows available/total licenses)
   - **Right**: Select users (shows existing product assignments)
   - **Center**: Click "Assign" or "Unassign"
4. The system validates:
   - At least one product and one user selected
   - Sufficient licenses available
   - No duplicate active license assignments

### Business Rules

- **Subscriptions**:
  - `expires_at` must be in the future
  - `expires_at` must be after `issued_at`
  - `number_of_licenses` must be >= 0

- **Users**:
  - Email must be unique across all users
  - Must belong to an account

- **License Assignments**:
  - User must belong to the specified account
  - Cannot assign duplicate active licenses for the same product
  - Cannot exceed available license count

### Service Layer

Business logic is encapsulated in the `LicenseAssignmentService`:

- `available_licenses_for_product(account, product)` - Calculates available licenses
- `total_licenses_for_product(account, product)` - Sums active subscriptions
- `used_licenses_for_product(account, product)` - Counts existing assignments
- `bulk_assign(account:, product_ids:, user_ids:)` - Bulk assignment with validation
- `bulk_unassign(account:, product_ids:, user_ids:)` - Bulk unassignment
- `products_with_license_info(account)` - Returns products with license metadata

## Internationalization

All user-facing messages are stored in `config/locales/en.yml`. The application uses Rails I18n for:

- Flash messages (notices and alerts)
- Error messages
- Form labels and placeholders
- Button text
- Navigation items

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

### Database Issues

If you encounter database errors:

```bash
bin/rails db:drop db:create db:migrate db:seed
```

### Asset Compilation Issues

If Tailwind CSS isn't loading properly:

```bash
bin/rails tailwindcss:build
```

### Test Database Issues

Reset the test database:

```bash
RAILS_ENV=test bin/rails db:reset
```

## Contributing

1. Follow the existing code style (checked by RuboCop)
2. Write tests for new features (target 100% coverage)
3. Keep controllers thin - move business logic to services
4. Use I18n for all user-facing strings
5. Follow TDD (Test-Driven Development) approach

## License

[Specify your license here]

## Support

[Add support contact information here]
