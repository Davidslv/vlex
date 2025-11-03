# License Management System

A Rails application for managing product licenses across accounts and users.
Administrators can create accounts, manage products, add users, create subscriptions, and assign licenses to users within accounts.

---

## Prerequisites

- Ruby 3.4.7 (see .ruby-version)
- Bundler
- SQLite3 (development/test) - Production Database should be discussed with the team

---

## Installation

```bash
# Install dependencies
bundle install

# Setup database
# For the purpose of this demo I have filled data in seeds.rb
bin/rails db:setup

# Start the server in development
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


### Key Feature:

Bulk License Assignment
  - Allows multiple products to be assigned/unassigned to several users in one operation

Pagination
  - Limited to 5 records per page (for demo purpose)


### What it doesn't do:

- Authentication
- Role Based Access and Policies
- Having an Organisation entity that could wrap all the functionality within and therefore allow several organisations in the application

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

The application uses SQLite3 for development and test environments.

Migrations are in `db/migrate/`. Run `bin/rails db:migrate` to apply them.

---

## Troubleshooting

```bash
# Reset database
bin/rails db:drop db:create db:migrate db:seed

# Prepare test database
bin/rails db:test:prepare
```
