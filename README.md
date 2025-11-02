# License Management System

A Rails application for managing product licenses across accounts and users. Administrators can create accounts, manage products, add users, create subscriptions, and assign licenses to users within accounts.

---

## Prerequisites

- Ruby 3.x
- Bundler
- SQLite3 (development/test)

---

## Installation

```bash
# Clone the repository
git clone <repository-url>
cd license-management-system

# Install dependencies
bundle install

# Setup database
bin/rails db:setup

# Start the server
bin/dev
```

Navigate to `http://localhost:3000`

---

## What It Does

This application provides operations for:

1. **Accounts** - Customer accounts
2. **Products** - Products that can be licensed
3. **Users** - Users belonging to accounts
4. **Subscriptions** - Subscription plans with license counts per account/product
5. **License Assignments** - Bulk assignment of product licenses to users

**Key Features:**
- Bulk license assignment (multiple products → multiple users in one operation)
- License availability tracking (total/used/available per product)
- Duplicate prevention
- Pagination (5 items per page)

---

## Architecture

- **Models** - Data layer with associations and validations
- **Controllers** - HTTP orchestration
- **Services** - Business logic (`BulkLicenseAssignmentService`)
- **Views** - ERB templates with Tailwind CSS


---

## Testing

```bash
# Run all tests
bundle exec rspec

# Run with coverage
COVERAGE=true bundle exec rspec
```

---

## Tech Stack

- Rails 8.0.4
- SQLite3 (development/test)
- Pagy (pagination)
- Tailwind CSS (styling)
- Stimulus (JavaScript)
- RSpec (testing)

---

## Database

The application uses SQLite3 for development and test environments. Migrations are in `db/migrate/`. Run `bin/rails db:migrate` to apply them.

---

## Troubleshooting

```bash
# Reset database
bin/rails db:drop db:create db:migrate db:seed

# Prepare test database
bin/rails db:test:prepare
```
