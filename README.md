# Where2Help

[![CI](https://github.com/where2help/where2help/actions/workflows/ci.yml/badge.svg)](https://github.com/where2help/where2help/actions/workflows/ci.yml)

# Development

## Run the project locally

Install the Ruby version from `.ruby-version` (rbenv, asdf, mise, ...) and the
bundled gems

    $ bundle install

Start Postgres in Docker (or use a local Postgres 12+ server)

    $ docker compose up -d db

Set up the database and load sample data

    $ export DB_HOST=localhost DB_USER=postgres
    $ bin/rails db:setup db:populate

Start up rails!

    $ bin/rails server

Run the test suite

    $ bin/rails db:create db:schema:load RAILS_ENV=test
    $ bin/rspec

# Deployment

Set up the following environment variables:

* DATABASE_URL
* SMTP_EMAIL_ADDRESS
* SMTP_EMAIL_PASSWORD
* FQDN
* SECRET_KEY_BASE
* RAILS_ENV
* RAILS_SERVE_STATIC_FILES
* RAILS_LOG_TO_STDOUT (optional, log to stdout instead of `log/production.log`)

The `fsw` branch is deployed by FSW by hand.

## CI

GitHub Actions (`.github/workflows/ci.yml`) runs the full RSpec suite against
Postgres on every push and pull request.

# Contributing to Where2Help

* Check out the latest master to make sure the feature hasn't been implemented or the bug hasn't been fixed yet.
* Check out the issue tracker to make sure someone already hasn't requested it and/or contributed it.
* Fork the project.
* Start a feature/bugfix branch, `master` should always be stable.
* Commit and push until you are happy with your contribution.
* Make sure to add tests for it, if possible.
* If you're interested in working on an issue that has been assigned to somebody, we encourage you to get in touch with them first!

## Styleguide

### Ruby / Rails
* for Rails, follow the best practices of the [Rails Style Guide](https://github.com/bbatsov/rails-style-guide)
* for Ruby code in general, follow the best practices of the [Ruby Style Guide](https://github.com/bbatsov/ruby-style-guide)

### Translations
* the application is bilingual: *English* & *German*
* everything visible to end users needs to be translated
  * views
  * ActiveRecord model-names and -attributes
  * error messages
* translation strings are kept in `/config/locales`
* please stick to the naming conventions:
  * model-names and model-attributes go into `active_record.<locale>.yml`
  * view-specific translations go into `views.<locale>.yml`
  * human language defaults go into `defaults.<locale>.yml`
  * if a gem needs a certain amount of translation strings, these go into `<gem_name>.<locale>.yml`
  * anything else *(helpers, etc.)* goes into `<locale>.yml`

### CSS

* use the .scss syntax
* use `@import` over to import styles in `application.css.scss`
* keep to the conventions of the `application.css.scss` manifest:
* the granularity of rules increases top to bottom *(general styles on top, more specific ones last)*
  * global rules go into `base/`
  * page specific styles into `pages/`
  * site-wide used component rules go into `base/components.scss` *(extract a components/ directory if it gets to big)*

## Development Environment

### Sample Data

To set up a development environment, you can run this command:

> Warning, this will drop your database :scream:

`bundle exec rake db:drop db:setup db:populate`

This will:

* drop your database
* re-create it
* load the schema (like running migrations but better)
* run seeds
* run the `lib/tasks/db/populate.task` command to load your database with fake data


On top of a bunch of other Event data and users, you will get:

* A volunteer with the email address `user@example.com` and password of `password`
* An NGO with the email address `ngo@example.com` and password of `password`
* An admin user with the email address `admin@example.com` and password of `password`

### Emails

You can use the gem `letter_opener` which opens your emails in a browser tab instead of just printing emails to the logs by running the app like this:

`ENABLE_LETTER_OPENER=1 bundle exec rails server`

If you run it without the `ENABLE_LETTER_OPENER` it will run as you would normally expect.

