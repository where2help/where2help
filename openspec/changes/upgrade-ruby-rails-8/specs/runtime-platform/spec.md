# Spec Delta

## Purpose

Defines the language, framework and database versions the application supports and the automated checks that prove a revision boots and passes its test suite on that stack.

## ADDED Requirements

### Requirement: Supported runtime versions
The application SHALL boot and serve requests on Ruby 3.4 and Rails 8.0 against PostgreSQL 12 or newer, with no dependency on end-of-life Ruby or Rails releases.

#### Scenario: Boot on supported stack
- **WHEN** the application is started with Ruby 3.4, the locked gem set and a PostgreSQL 16 database
- **THEN** `bin/rails runner 'puts Rails.version'` prints an 8.0.x version and `bin/rails zeitwerk:check` reports no autoloading errors

#### Scenario: No deprecated framework behaviour
- **WHEN** the test suite runs with deprecations raised as errors
- **THEN** no Rails deprecation warning is emitted

### Requirement: Continuous integration
Every push and pull request SHALL run the full RSpec suite against a PostgreSQL service in GitHub Actions, and the result SHALL be visible on the pull request.

#### Scenario: Green suite on pull request
- **WHEN** a pull request is opened against the deploy branch
- **THEN** the CI workflow installs the locked gems, loads the schema and runs `bundle exec rspec`, reporting success or failure as a check on the pull request

### Requirement: Container build
The repository SHALL provide a container image definition that builds on the supported Ruby version without manual steps.

#### Scenario: Docker build succeeds
- **WHEN** `docker compose build` is run from a clean checkout
- **THEN** the image builds using a Ruby 3.4 base and `bundle install` completes without native-extension failures

### Requirement: No Redis dependency
The application SHALL NOT require a Redis server in any environment.

#### Scenario: Production boot without Redis
- **WHEN** the application boots in the production environment with no `REDIS_URL` set and no Redis reachable
- **THEN** it serves requests normally and no cable or cache adapter attempts a Redis connection
