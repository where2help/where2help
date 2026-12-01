# Deploying the Ruby 3.4 / Rails 8 upgrade

Runbook for `openspec/changes/upgrade-ruby-rails-8` (design: Migration Plan).
The deploy replaces Ruby 2.5 / Rails 5.2 in one step. The only schema change is
`20261201120000_remove_api_token_from_users` (drops `users.api_token`,
`users.api_token_valid_until` and their index).

Rehearsed on 2026-12-01 against a production clone: a database built and
populated by the Rails 5.2 release in production mode (27 users with API tokens,
7 NGOs, 70 events, 3,268 participations), then upgraded and rolled back with the
commands below. Results are at the end.

## Before the deploy

1. **Postgres 12 or newer.** `psql "$DATABASE_URL" -c 'select version()'`.
   Record the result in `docs/upgrade-qa-final.md` (task 13.1).
2. **Ruby 3.4 on the host** (or deploy the Docker image). Build dependencies:
   `build-essential libpq-dev libyaml-dev`, plus Node.js as the JS runtime for
   `assets:precompile`. Keep the old Ruby 2.5 installed until the release has
   run for a day: rollback needs it.
3. **Environment.** Unchanged variables: `DATABASE_URL`, `SECRET_KEY_BASE`,
   `FQDN`, `RAILS_ENV`, `RAILS_SERVE_STATIC_FILES`. `rails_12factor` is gone:
   set `RAILS_LOG_TO_STDOUT=1` if logs were collected from stdout. Optional:
   `RAILS_MAX_THREADS` (default 5), `WEB_CONCURRENCY` (default 0).
4. **Backup.**

       pg_dump -Fc "$DATABASE_URL" > where2help-before-rails8-$(date +%F).dump

## Deploy

From the release checkout (branch `upgrade`, or `fsw` after merge):

    bundle config set --local deployment true
    bundle config set --local without 'development test'
    bundle install
    RAILS_ENV=production bin/rails db:migrate
    RAILS_ENV=production bin/rails assets:precompile
    # restart Puma (systemd / init script / container restart)
    bundle exec whenever --update-crontab

What visitors notice: everyone is signed out once (Rails 7 changed the cookie
key derivation). Passwords are unchanged. `/api/v1/*` responds 404.

## Verify

1. `curl -sI https://$FQDN/` returns 200.
2. Sign in as a volunteer and as an NGO with existing accounts.
3. Admin dashboard `/admin` loads; the date filter updates.
4. Watch the log for one day for 500s and `ActionDispatch::Cookies` errors.
5. Run the manual QA checklist (design D12) and record it in
   `docs/upgrade-qa-final.md`.

## Rollback

Option A, keep the data written since the deploy (only the migration is
reversed; it recreates empty `api_token` columns):

    # still on the new release
    RAILS_ENV=production bin/rails db:rollback STEP=1
    # check out the previous release, then with Ruby 2.5:
    bundle install
    RAILS_ENV=production bundle exec rails assets:precompile
    # restart Puma
    bundle exec whenever --update-crontab

Option B, restore the backup (loses everything written since the deploy):

    pg_restore --clean --if-exists -d "$DATABASE_URL" where2help-before-rails8-YYYY-MM-DD.dump

Sessions are lost either way.

## Rehearsal results (2026-12-01, production clone)

| Step | Result |
|---|---|
| Baseline release (Ruby 2.5.1 / Rails 5.2) creates and populates the clone in production mode | 27 users (all with `api_token`), 7 NGOs, 70 events, 225 shifts, 3,268 participations |
| `bundle install`, `db:migrate` on Ruby 3.4 / Rails 8 | OK in deployment mode (`without development test`, 132 gems, no dev/test gems). Migration drops the two columns and the index in 3 ms; schema version 20261201120000. **Found and fixed:** `require "logger"` in `config/boot.rb` (a Rails < 7.1 workaround) made deployment-mode boot fail with "already activated logger 1.6.4"; removed. |
| `assets:precompile`, Puma in production | OK, `GET /` 200, `/api/v1/events` 404, no 500s in the log |
| Sign in with a password hashed by the old release (volunteer and NGO) | OK: `user@example.com`, `ngo@example.com`, `admin@example.com` (bcrypt hashes written by Rails 5.2 / Devise 4.7) sign in; admin dashboard renders |
| Data intact after migrate | 27 users, 7 NGOs, 70 events, 225 shifts, 3,268 participations, same as before |
| `whenever --update-crontab` (dry run: `whenever`) | `bundle exec whenever` prints the existing cron line (`db:anonymize_deleted_users`, monthly); `--update-crontab` needs cron on the host |
| Rollback option A: `db:rollback STEP=1` on the new release, old release boots and serves pages | OK: rollback recreates `api_token`, `api_token_valid_until` and the partial index; the Rails 5.2 release on Ruby 2.5 boots, serves `/`, signs in all three accounts, and creates a user with an API token |
| Rollback option B: `pg_restore` of the pre-deploy dump | OK: 27 users (27 with API tokens), 3,268 participations, schema version 20220315143024 |
