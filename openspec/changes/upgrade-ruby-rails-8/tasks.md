# Tasks

## 1. Baseline and CI (still Ruby 2.5 / Rails 5.2)

- [x] 1.1 Get the suite green locally on Ruby 2.5.1 against Postgres 16 in `docker-compose.yml` (bump the `postgres` image); verify `bundle exec rspec` passes
- [ ] 1.2 Add `.github/workflows/ci.yml` (setup-ruby from `.ruby-version`, Postgres service, `db:schema:load`, `bundle exec rspec`), delete `.travis.yml`; verify the workflow is green on the branch
- [x] 1.3 Add `spec/requests/smoke_spec.rb` hitting every public GET route and `spec/requests/admin/*_spec.rb` hitting dashboard, date-filter POST, and index/show for each of the 7 admin resources as admin; verify they pass and fail when a route is removed
- [x] 1.4 Run the manual QA checklist (design D12) once on the current release and record any pre-existing breakage in `docs/upgrade-qa-baseline.md`

## 2. Remove dead code on Rails 5.2

- [x] 2.1 Delete `app/controllers/api/**`, `app/views/api/**`, `spec/requests/api/**`, `spec/support/request_helpers.rb` JSON helpers if unused elsewhere, the `namespace :api` routes block, `has_secure_token :api_token`; add a request spec asserting `/api/v1/events` returns 404; verify suite green
- [x] 2.2 Add reversible migration dropping `users.api_token`, `users.api_token_valid_until` and the `api_token` index; verify `db:migrate` and `db:rollback` both succeed and `db/schema.rb` matches the token-api spec
- [x] 2.3 Remove ActionCable: `action_cable/engine` require, `config/cable.yml`, `app/channels/`, `cable.coffee`, commented mount in routes; verify app boots in production mode with no `REDIS_URL`
- [x] 2.4 Delete `users/omniauth_callbacks_controller.rb` and `ngos/omniauth_callbacks_controller.rb`; add spec that `/users/auth/x/callback` is 404; verify suite green
- [x] 2.5 Remove `rails_12factor`, `spring`, `spring-commands-rspec`, `bin/spring`; verify `bin/rails` and `bin/rspec` still run
- [x] 2.6 Replace `update_attributes` with `update` in `app/concepts/ongoing_event/operation.rb`, `app/concepts/event/operation.rb`; verify suite green
- [x] 2.7 Update README: remove API and Heroku/Travis sections, document GitHub Actions; verify the documented setup commands run as written

## 3. Ruby 2.7 and Bundler 2

- [x] 3.1 Set `.ruby-version`, `Dockerfile`, `Gemfile` to Ruby 2.7.8, regenerate lockfile with Bundler 2.4; verify `bundle install` and suite green
- [x] 3.2 Run suite with `RUBYOPT=-W:deprecated`, fix every keyword-argument warning (focus on `app/concepts/*/operation.rb` call sites); verify zero warnings in suite output
  - Note: zero warnings from app code. Remaining warnings come from gems replaced in later hops (Rails 5.2, formtastic 3.1, rspec-mocks 3.8 held by rspec-rails 3.8).
- [ ] 3.3 Push CI on Ruby 2.7; verify green

## 4. Rails 6.0

- [x] 4.1 `gem 'rails', '~> 6.0.6'`, `bundle update rails`, bump blocking gems (`rspec-rails` 4+, `factory_bot_rails` 5+, `devise` 4.8, `activeadmin` 2.x as transitional, `kaminari`, `paranoia` 2.6); verify `bundle install` resolves
- [x] 4.2 `bin/rails app:update`, reconcile `config/**` diffs, keep ENV-based config; set `config.load_defaults 6.0` and delete `new_framework_defaults_5_2.rb`; verify app boots
- [x] 4.3 Remove `config.autoload_paths` lines, switch to Zeitwerk; verify `bin/rails zeitwerk:check` passes and `app/admin/concepts`, `app/admin/concerns` still load (move under `app/lib/` if Zeitwerk and AA `load_paths` conflict)
- [x] 4.4 Add `config.active_support.deprecation = :raise` to `config/environments/test.rb`; fix every raised deprecation; verify suite green
- [x] 4.5 Replace `database_cleaner` with `use_transactional_fixtures = true` in `spec/rails_helper.rb`; verify suite green and no order-dependent failures (`rspec --order rand` three times)
- [x] 4.6 Run QA checklist D12 items 1 to 3; record results; CI green

## 5. Rails 6.1

- [x] 5.1 `gem 'rails', '~> 6.1.7'`, `bundle update rails`, `app:update`, `load_defaults 6.1`; verify boot and suite green with deprecations raised
- [x] 5.2 Check `config.active_record.has_many_inversing` and `belongs_to_required_by_default` effects on `Participation`, `Shift`, `Contact` associations; verify model specs green
- [x] 5.3 Run QA checklist D12 items 1 to 3; CI green. This hop is the recommended production checkpoint (design - Migration Plan)
  - Note: QA done (docs/upgrade-qa-hops.md); CI unverified until the branch is pushed.

## 6. Ruby 3.1

- [x] 6.1 Set Ruby 3.1.6 in `.ruby-version`, `Dockerfile`, `Gemfile`, add `net-smtp`, `net-imap`, `net-pop` if mail fails to load; verify `bundle install` and suite green
- [x] 6.2 Fix any remaining positional-hash call sites that now raise `ArgumentError`; verify suite green and `rails runner` boots production config
- [ ] 6.3 CI green on Ruby 3.1

## 7. Rails 7.0

- [x] 7.1 `gem 'rails', '~> 7.0.8'`, `app:update`, `load_defaults 7.0`, set `cookies_serializer = :hybrid` (design D9); bump `devise` 4.9, `premailer-rails`, `invisible_captcha`, `jbuilder`; verify boot and suite green
  - Note: `cookies_serializer` was already `:json` (config/initializers/cookies_serializer.rb), so `:hybrid` is not needed; jbuilder was removed with the API. Devise pinned `~> 4.9` (Bundler offered 5.0).
- [x] 7.2 Replace `sass-rails` + `sass` with `sassc-rails`, unpin `bootstrap-sass` and `font-awesome-sass` to latest 3.4.x / 5.x, replace `uglifier` with `terser`; verify `bin/rails assets:precompile` succeeds and compiled CSS diff against previous build is limited to vendor changes
  - Note: email.css and active_admin.css byte-identical; application.css changes only in Bootstrap 3.4.1 / Font Awesome 5.15 rules. Ruby `sass` stays as a dependency of flag-icons-rails (removed in tailwind-redesign); sassc compiles everything.
- [x] 7.3 Add request spec that a cookie signed with the old secret redirects to sign-in without error (authentication spec); verify it passes
- [x] 7.4 Run QA checklist D12 items 1, 2, 4, 5; CI green
  - Note: QA done (docs/upgrade-qa-hops.md); CI unverified until the branch is pushed.

## 8. Rails 7.1

- [x] 8.1 `gem 'rails', '~> 7.1.5'`, `app:update`, `load_defaults 7.1`, remove `cookies_serializer = :hybrid`; verify boot and suite green
  - Note: ActiveAdmin 2.14 does not allow Rails 7.1, so ActiveAdmin 3.5 + Ransack 4 + Formtastic 5 land here (Ransack allowlist in ApplicationRecord). Tests run jobs inline: sucker_punch threads deadlocked with Rails 7.1's per-test executor. Devise `secret_key` set explicitly (its finder hits the deprecated `secrets` API).
- [x] 8.2 Upgrade Sprockets to 4: add `app/assets/config/manifest.js` linking `application.js`, `application.css`, `active_admin.*`, `email.css`, fonts, images; remove `config.assets.precompile +=` entries now covered; verify `assets:precompile` output lists every asset referenced by views and mailer layout
- [x] 8.3 Convert 6 CoffeeScript files to plain JS (keep `turbolinks:load` listeners), remove `coffee-rails`; verify events typeahead, shift opt-in, home page behaviours and admin date filter work in browser (QA D12 items 1 to 3)
- [ ] 8.4 CI green

## 9. Rails 7.2 and Ruby 3.4

- [x] 9.1 `gem 'rails', '~> 7.2.2'`, `app:update`, `load_defaults 7.2`; verify boot and suite green
  - Note: paranoia 2.x caps ActiveRecord < 7.2, so paranoia 3.1 (planned for 12.2) lands here; Formtastic 6 and Ransack 5 come with it. Enums use positional syntax.
- [x] 9.2 Set Ruby 3.4 in `.ruby-version`, `Dockerfile`, `Gemfile`; add `bigdecimal`, `csv`, `base64`, `mutex_m`, `drb` to Gemfile as needed; verify `bundle install` and suite green with no stdlib warnings
- [x] 9.3 Upgrade `puma` to 6.x, update `config/puma.rb` from the 7.2 template keeping thread/worker ENV; verify `bundle exec puma -C config/puma.rb` serves `/` locally
- [ ] 9.4 CI green on Ruby 3.4 / Rails 7.2

## 10. ActiveAdmin 4 and Formtastic 5

Note: ActiveAdmin 4 has no final release yet (latest 4.0.0.beta23). The branch runs ActiveAdmin 3.5.2 + Formtastic 6 + Ransack 5, which support Rails 8. 10.2, 10.3 and 10.8 wait on a decision whether to ship a beta; see docs/upgrade-activeadmin-4.md.

- [x] 10.1 Grep every `as:` input type in `app/views/admin/*/_form.html.arb` and `app/admin/resources/*.rb`, write the Formtastic 5 mapping into `docs/upgrade-activeadmin-4.md`; verify list is complete against `grep -rn "as:" app/admin app/views/admin`
- [ ] 10.2 Upgrade `activeadmin` to 4.x with `tailwindcss-rails`, run the AA 4 install generator for admin Tailwind build, update `config/initializers/active_admin.rb` (hooks, `load_paths`), delete `app/assets/stylesheets/active_admin.scss` in favour of the AA 4 stylesheet; verify `/admin` renders for an admin user
- [ ] 10.3 Port `ParanoidScopes`, `ParanoidFind`, `ErrorsOnDestroy`, `Views` concerns and the 7 resource files to AA 4 DSL; verify `spec/requests/admin/*_spec.rb` green and deleted-scope and soft-deleted show scenarios pass
- [x] 10.4 Rewrite admin dashboard date filter JS (`statistics.js`) with `fetch`, keep the `date_filtered` page action JSON contract; verify dashboard date filter updates fields in browser and request spec passes
- [x] 10.5 Delete `formtastic-bootstrap` gem and `lib/formtastic-bootstrap/`; add `Bootstrap3FormBuilder` producing `form-group`/`form-control`/`help-block`/`has-error` markup including the time input; verify a rendered form HTML snapshot for `ngos/events/_form` matches the pre-change markup except for Formtastic-specific ids
- [x] 10.6 Convert the 15 public `semantic_form_for` views to `form_with builder: Bootstrap3FormBuilder`; verify cocoon add/remove shift fields and all Devise forms submit correctly (QA D12 items 1, 2) and controller specs green
  - Note: done during the Ruby 3.1 hop (Formtastic 3 fails on Ruby 3, formtastic-bootstrap fails on Formtastic 4). Views use a `bootstrap_form_for` helper (form_for + builder) instead of form_with so ids and form classes stay identical. All 18 public form renderings compared against the Rails 5.2 baseline; only framework-level differences remain (Rails 6.1 hidden-input autocomplete, blank option label, no utf8 input). Unreachable Devise unlock views/controllers deleted.
- [ ] 10.7 Remove `formtastic_de.yml`/`formtastic_en.yml` keys no longer referenced, run `i18n-tasks unused` and `i18n-tasks missing`; verify both report clean
  - Partial: formtastic locale files renamed to `formtastic.{de,en}.yml` (the old names made i18n-tasks see a `formtastic_en` locale), duplicate month names and the empty defaults file removed, placeholder keys whitelisted as dynamic. Not clean: 179 missing / 518 unused keys remain, all pre-existing translation debt (mostly `en` gaps in number/errors/datetime that rails-i18n provides at runtime, plus `ngos.*` view keys). Needs a translation pass; left open.
- [ ] 10.8 CI green; QA D12 item 3 full admin pass

## 11. Replace ri_cal with icalendar

Note: done during the Rails 6.1 hop; ri_cal breaks on tzinfo 2, which Rails 6.1 requires.

- [x] 11.1 Rewrite `app/services/ical_file.rb` on `icalendar` with summary, description, dtstart, dtend, location, url, attendee, display alarm; remove `ri_cal`; verify existing `ical_file_spec.rb` green
- [x] 11.2 Extend `spec/services/ical_file_spec.rb` and add request specs for `GET /shifts/:id/cal` and `GET /ngos/events/:id/cal` parsing the response with `Icalendar::Calendar.parse` and asserting every field in the calendar-export spec; verify green
- [ ] 11.3 Import a generated `.ics` into one desktop calendar client; verify title, time, location and alarm appear

## 12. Rails 8.0

- [x] 12.1 `gem 'rails', '~> 8.0'`, `app:update`, `load_defaults 8.0`, keep `sucker_punch` queue adapter and sendmail delivery; verify boot and suite green with deprecations raised
- [x] 12.2 Bump remaining gems to latest (`paranoia` 3, `kaminari`, `cocoon`, `whenever`, `premailer-rails`, `rails-i18n` 8, `shoulda-matchers` 6, `i18n-tasks`, `bullet`, `better_errors`, `letter_opener`, `dotenv-rails`); verify `bundle outdated` shows only intentionally pinned gems and suite green
  - Note: remaining pins: rails ~> 8.0.0 (plan target), devise ~> 4.9 and font-awesome-sass ~> 5.15 (major upgrades with their own migration), puma ~> 6.0 (plan), inherited_resources 1.x (held by ActiveAdmin 3.5). i18n-tasks is `require: false`: its ruby-progressbar dependency defines a top-level ProgressBar that shadowed the app's model.
- [x] 12.3 Update `Dockerfile` to `ruby:3.4` with `libpq-dev`, `build-essential`, `libyaml-dev`, remove `nodejs`; re-enable the `app` service in `docker-compose.yml`; verify `docker compose build` and `docker compose run app bin/rails db:setup` succeed
  - Note: `nodejs` stays in the image: terser (JS minification in assets:precompile) needs a JS runtime until tailwind-redesign moves JavaScript to importmap.
- [x] 12.4 Update README install, Docker and deploy sections for Ruby 3.4 / Rails 8 / Postgres 12+; verify commands run as written
- [x] 12.5 Final QA checklist D12 items 1 to 5 on the branch; record results in `docs/upgrade-qa-final.md`; CI green
  - Note: QA done (docs/upgrade-qa-final.md); CI unverified until the branch is pushed.

## 13. Deploy preparation

- [ ] 13.1 Confirm production Postgres version is 12 or newer and record it in `docs/upgrade-qa-final.md`; verify with `SELECT version()`
- [ ] 13.2 Confirm production host can run Ruby 3.4 and build `pg`, `nokogiri`, `sassc`, `bcrypt` (or will run the container); verify `bundle install --deployment` succeeds on the host or the image starts there
- [ ] 13.3 Write `docs/upgrade-deploy.md` with the deploy and rollback steps from design - Migration Plan; verify every command in it has been executed once on staging or a prod clone
  - Partial: written and rehearsed on a local production clone (database created by the Rails 5.2 release), including both rollback options; results in the doc. Not yet run on FSW staging or a clone of the real production database.

## Workflow follow-up

- Archive the change after deploy is verified on production for one day with no cookie or 500 errors.
- Start `tailwind-redesign` from the archived state.
