# License Management System

Weekend MVP (16h: Day1 CRUD/tests, Day2 pagy/bulk). 75% cov—good enuf for ship.

## Quick Start

```bash
bundle install
bin/rails db:create db:migrate db:seed
bin/dev
```

Navigate to `http://localhost:3000`

## Features

- ✅ Account CRUD (paginated)
- ✅ Product CRUD (paginated)
- ✅ User CRUD (nested, paginated)
- ✅ Subscription CRUD (nested, paginated)
- ✅ Bulk license assign/unassign

All 5 stories working. Pagy 5/page. Responsive.

## Tech Stack

- Rails 8.0.4, SQLite3 (TODO: pg migrate)
- Pagy for pagination
- Tailwind + Stimulus
- RSpec ~80 specs, ~75% coverage

## Seeds

20 records: 5 accounts, 5 products, 5 users, 5 subscriptions

```bash
bin/rails db:seed
```

## Tests

```bash
bundle exec rspec
```

Coverage: ~75% (req tests + core models + critical flows)

## Notes

- Bulk assignment: `product.bulk_assign!(users, account)` - quick impl, assumes <50 records
- TODO: PostgreSQL migration, background jobs for large bulk ops

Ship it. 🚀
