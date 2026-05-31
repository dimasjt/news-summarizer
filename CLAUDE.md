# News Summarizer

A personal learning project for exploring AI integration in a Rails application. Focuses on using Claude/LLM APIs to summarize news articles.

## Runtime Versions

- Ruby: 3.4.9 (see `.ruby-version`)
- Node: 24.14.0 (see `.node-version`)
- Rails: 8.1.3

## Tech Stack

- **Backend:** Ruby on Rails 8.1.3, SQLite3 (dev/test), Puma
- **Frontend:** Hotwire (Turbo + Stimulus), Bootstrap, Propshaft, importmap
- **CSS:** Sass via PostCSS (`yarn build:css`)
- **Jobs:** SolidQueue (background processing)
- **Cache:** SolidCache
- **WebSockets:** SolidCable
- **Deployment:** Kamal + Docker

## Common Commands

```bash
# Start development server (Rails + CSS watcher)
bin/dev

# Run tests
bin/rails test
bin/rails test:system

# Linting & security
bin/rubocop
bin/brakeman
bin/bundler-audit

# CI checks (runs all of the above)
bin/ci

# Database
bin/rails db:migrate
bin/rails db:seed
bin/rails console
```

## Project Structure

```
app/
├── controllers/       # Rails controllers
├── models/            # ActiveRecord models
├── views/             # ERB templates
├── javascript/        # Stimulus controllers (importmap)
├── jobs/              # SolidQueue background jobs
├── assets/
│   └── stylesheets/   # application.bootstrap.scss
config/
├── routes.rb
├── database.yml       # SQLite3, separate DBs for cache/queue/cable
db/
├── schema.rb
test/                  # Minitest, parallel execution, Capybara system tests
```

## Database

SQLite3 with Rails 8.1 multi-database setup:
- Primary: `storage/development.sqlite3`
- Cache: `storage/development_cache.sqlite3`
- Queue: `storage/development_queue.sqlite3`
- Cable: `storage/development_cable.sqlite3`

## AI Integration

This project is a learning vehicle for integrating AI APIs. Planned integrations:
- OpenAI API (via `ruby-openai` gem) for summarization
- Background jobs (SolidQueue) to fetch and summarize articles asynchronously
- Store API keys in Rails encrypted credentials (`bin/rails credentials:edit`)

## Testing

Minitest with parallel execution. Fixtures in `test/fixtures/`. System tests use Capybara + Selenium.

```bash
bin/rails test                  # unit + integration
bin/rails test:system           # browser-based system tests
bin/rails test test/models/     # specific directory
```

## CI/CD

GitHub Actions (`.github/workflows/ci.yml`) runs on PRs and pushes to main:
1. Brakeman (static security analysis)
2. Bundler-audit (gem vulnerability scan)
3. Importmap audit (JS vulnerability scan)
4. RuboCop (Ruby style)
5. Tests

## Conventions

- Ruby style: RuboCop Omakase preset (`.rubocop.yml`)
- No JavaScript bundler — uses importmap for JS, `yarn build:css` for CSS only
- Background work goes in `app/jobs/` using SolidQueue
- Service objects go in `app/services/` (create directory as needed)
