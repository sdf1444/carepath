# CarePath

CarePath is a portfolio Ruby on Rails application demonstrating a clinician caseload and patient-care workflow. It provides role-aware caseload management, controlled care-pathway transitions, outcome tracking and an auditable history of workflow changes.

> **Portfolio only:** all names and clinical information are synthetic. CarePath is not a medical device, does not provide medical advice or diagnosis, and must not be used with real patient data.

## Documentation

- [User guide](USER_GUIDE.md) - use the application, complete care workflows, and use AI features.
- [Architecture and operations](#architecture) - technical structure and verification commands.

## Stack

Ruby 3.4.13, Rails 8.1.4.1, Tailwind CSS, Propshaft, Hotwire/Turbo, PostgreSQL, Sidekiq/Redis, RSpec, Docker and GitHub Actions.

## Features

- Clinician, clinical-lead and admin roles
- Clinician-specific caseload dashboard
- Patient search and stage filtering
- Server-enforced pathway: Referral → Assessment → Treatment → Review → Treatment/Discharged
- Transactional transition service with authorisation and optimistic locking
- Immutable transition audit records
- Synthetic outcome history
- Overdue-action background job
- Auditable AI case briefs with a deterministic offline provider and optional OpenAI-compatible provider
- RSpec service/model/job/request/policy/system tests
- Docker Compose development environment and CI workflow
- Pundit role and patient authorization
- Structured, auditable asynchronous AI case briefs
- Provider retries, response limits, retention, cost metadata and CSV audit export

## Engineering standards

- Authorization is scoped by Pundit policies and patient ownership.
- AI generation is asynchronous, deduplicated, schema-validated and persisted with prompt/model provenance.
- Provider calls are bounded, retried safely and observed without logging raw patient prompts or content.
- Care transitions remain transactional, locked and auditable.

## Verification

CI verifies dependencies, runs Brakeman, prepares PostgreSQL, boots Rails and runs RSpec, including RackTest system workflows. A local run requires Ruby 3.4.13, PostgreSQL and Redis.

## Run with Docker

```bash
docker compose build
docker compose up
```

Then visit `http://localhost:3000`. On first boot the database is prepared; seed it once with:

```bash
docker compose exec web bin/rails db:seed
```

## Run locally

Requires Ruby 3.4.13, PostgreSQL and Redis.

```bash
bundle install
bin/rails db:prepare
bin/rails db:seed
bin/dev
```

`bin/dev` runs the Rails server and rebuilds Tailwind CSS as templates change. For production assets, run `bin/rails assets:precompile`.

## Tests

```bash
RAILS_ENV=test bin/rails db:prepare
bundle exec rspec
```

## Architecture

Controllers remain thin. `CarePath::Transition` owns the care-path invariant: it checks actor authorisation, validates the requested state transition, locks the patient row, updates the current state and writes the audit event in one database transaction. A failed operation therefore leaves the workflow unchanged.

The application intentionally uses Rails-rendered views with Turbo rather than a separate SPA/API. This keeps a small workflow application cohesive while still providing responsive navigation and form submissions.

## Operations

Configure `CAREPATH_AI_PROVIDER=deterministic` for offline demos or `openai` for an OpenAI-compatible provider. Optional provider settings include `OPENAI_API_KEY`, `CAREPATH_AI_MODEL`, `CAREPATH_AI_BASE_URL`, `CAREPATH_AI_RETENTION_DAYS`, `CAREPATH_AI_DAILY_LIMIT`, `CAREPATH_AI_INPUT_COST_PER_TOKEN` and `CAREPATH_AI_OUTPUT_COST_PER_TOKEN`.

Run `bin/rails ai:retention` for AI retention or schedule `AiInsightRetentionJob.perform_later(retention_days: ...)`.

## Licence

MIT — demonstration/portfolio use only.
