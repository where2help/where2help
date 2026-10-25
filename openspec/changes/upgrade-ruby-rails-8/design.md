# Design

## Context

See proposal.md - Why. Current state that shapes the approach:

- Ruby 2.5.1, Rails 5.2.4.2, `config.load_defaults 5.1`, Bundler 1.17, Sprockets 3, Ruby Sass 3.7, Bootstrap 3 via `bootstrap-sass`, ActiveAdmin 1.3.1 + Formtastic 3 + `formtastic-bootstrap` 3.1.1 (monkeypatched in `lib/formtastic-bootstrap/`).
- 88 Ruby files, 32 spec files (models, controllers, API requests, iCal service, anonymize rake task). No system or feature specs. Views and JS are only covered by manual QA.
- `app/concepts/<model>/operation.rb` defines `Event::Operation`, `OngoingEvent::Operation`, etc. inside the namespace of an existing model constant, loaded via `config.autoload_paths`. `app/models/progress_bar.rb` coexists with `app/models/progress_bar/`.
- Two Devise scopes (`User`, `Ngo`) with custom controllers per scope. `Ngo#active_for_authentication?` adds admin confirmation on top of email confirmation.
- Soft delete on 7 models via `paranoia`; admin concerns `ParanoidScopes`, `ParanoidFind`, `ErrorsOnDestroy`, `Views` wrap ActiveAdmin resources and render arb/builder templates from `app/views/admin/`.
- Production is a single long-lived host: `delivery_method = :sendmail`, `whenever` cron, `sucker_punch` in-process jobs, `RAILS_SERVE_STATIC_FILES`, ENV via dotenv, no encrypted credentials. Prod Postgres version is unknown.
- `master` was last touched 2020; `fsw` is the production branch. Travis CI config references a dead service.

## Goals / Non-Goals

**Goals:**
- Reach Ruby 3.4 / Rails 8.0 with the existing RSpec suite green at every intermediate hop, so each hop is a reviewable, revertable commit range.
- Keep the public UI pixel-identical (Bootstrap 3, jQuery, Turbolinks stay) so the upgrade can be verified by behaviour only.
- Remove dead weight that would otherwise need porting: API v1, ActionCable, OmniAuth stubs, `rails_12factor`, `spring`, CoffeeScript, `ri_cal`, `formtastic-bootstrap`.
- Replace Travis with GitHub Actions before touching versions, so every hop has a green baseline.

**Non-Goals:**
- Tailwind, Propshaft, importmap, dropping jQuery or Turbolinks: all in `tailwind-redesign`.
- Rails 8 extras (Solid Queue, Solid Cache, Kamal, Thruster, authentication generator). `sucker_punch`, `whenever`, sendmail stay.
- Encrypted credentials. `secret_key_base` continues to come from ENV.
- Postgres server upgrade. The plan requires PG 12+ but does not perform the server upgrade; it is an infrastructure prerequisite to verify.
- Rewriting business logic in `app/concepts`.

## Decisions

### D1. Hop one minor version at a time, Ruby and Rails interleaved
Rails 5.2 → 6.0 → 6.1 → 7.0 → 7.1 → 7.2 → 8.0, with Ruby 2.5 → 2.7 before 6.0, Ruby 3.1 after 6.1, Ruby 3.3/3.4 after 7.2. Each hop: bump `rails`, `bundle update --conservative`, `bin/rails app:update`, reconcile config diffs, bump `load_defaults`, fix deprecations, run suite, commit.
Alternative considered: jump 5.2 → 8.0 directly. Rejected: deprecation messages that name the replacement API only exist in the intermediate versions; a direct jump turns guided fixes into guesswork, and Ruby 2.5 cannot even load Rails 6.1+.

### D2. Delete before upgrading
API v1, ActionCable, OmniAuth controllers, `rails_12factor`, `spring` are removed on Rails 5.2 first, with the suite green. Reason: less code to carry through six hops; the deletions are reviewable on their own.

### D3. Zeitwerk naming for `app/concepts`
Keep `app/concepts` and `app/services` as autoload roots (Rails 6+ picks up `app/*` automatically; the explicit `autoload_paths` lines go away). `app/concepts/event/operation.rb` must define `Event::Operation`, which it already does; `Event` resolves to the model because both roots are autoload roots. `bin/rails zeitwerk:check` is the gate at the 6.0 hop. `app/concepts/command.rb` and `operation.rb` define top-level `Command` and `Operation` constants; keep them, Zeitwerk is fine with that.
Alternative: move concepts under `app/models`. Rejected: unnecessary churn.

### D4. ActiveAdmin 4.x directly, Tailwind only for admin
Jump 1.3 → 4.x at the Rails 7.2 hop (AA 4 requires Rails 7.0+ and Ruby 3.0+ per its gemspec; verify the exact floor at implementation time). AA 4 ships its own Tailwind build via `tailwindcss-rails`; this is admin-only CSS and does not touch `application.scss`. Formtastic becomes 5.x; admin forms in `app/views/admin/*/_form.html.arb` are checked against Formtastic 5 input names. `ParanoidScopes`, `ParanoidFind`, `ErrorsOnDestroy`, `Views` concerns are re-tested; AA 4 changed `config.before_action` hooks and dropped jQuery UI, so `statistics.js.coffee` (date filter AJAX) is rewritten as plain JS using `fetch`.
Alternative: stop at AA 3.x (still Sprockets + jQuery). Rejected by the user; 4.x matches the upcoming Tailwind redesign and avoids a second admin migration later. Trade-off: admin look changes in this change, not in the redesign.

### D5. `formtastic-bootstrap` removal
Admin forms: Formtastic 5 native, styled by AA 4. Public forms (15 `semantic_form_for` views in `ngos/`, `users/`, `shifts/`, `ongoing_events/`): convert to `form_with` producing the same Bootstrap 3 markup (`form-group`, `form-control`, `help-block`, `has-error`) via a small custom `FormBuilder` in `app/helpers` or `lib/`. `lib/formtastic-bootstrap/inputs/base/timeish.rb` is deleted; the time input it patched is reimplemented in the builder.
Alternative: vendor `formtastic-bootstrap` into `lib/` and patch for Formtastic 5. Rejected: the gem is 3 years unmaintained, and its markup is thrown away in `tailwind-redesign` anyway. The custom builder is throwaway too but is ~100 lines instead of a vendored gem.

### D6. `ri_cal` → `icalendar`
`IcalFile#call` returns a string; keep the signature, rebuild `cal` with `Icalendar::Calendar`. `icalendar` has no `alarm` convenience, so `event.alarm do |a| a.action = "DISPLAY"; a.description = title; a.trigger = "-PT15M" end`. Extend `spec/services/ical_file_spec.rb` to parse the output with `Icalendar::Calendar.parse` and assert fields (today it only asserts private attributes).
Alternative: keep `ri_cal` and hope. Rejected: last release 2010, untested on Ruby 3, uses `DateTime` APIs that warn on 3.x.

### D7. Sprockets 4 + sassc-rails, keep everything else
Add `app/assets/config/manifest.js` linking `application.js`, `application.css`, `active_admin.css`, `active_admin.js`, `email.css`, fonts and images. Swap `sass-rails` for `sassc-rails`; `bootstrap-sass` 3.3.7, `font-awesome-sass` 5.0.9 (unpin both to latest 3.4.x / 5.x, the CentOS 6 GCC constraint in the Gemfile comment is obsolete). Convert 6 `.coffee` files (150 lines) to plain JS by hand; keep `turbolinks:load` listeners. `uglifier` → `terser`.
Alternative: skip to Propshaft now. Rejected: Propshaft has no Sass; would force the Tailwind migration into this change.

### D8. Test stack
`rspec-rails` 7, `factory_bot_rails` 6 (dynamic attribute blocks are already used, verify no static attributes remain), `shoulda-matchers` 6, `rails-controller-testing` kept (controller specs use `assigns`/`render_template`). Drop `database_cleaner`; set `use_transactional_fixtures = true`. Add `config.active_support.deprecation = :raise` in `test.rb` from the 6.0 hop onward so the suite is the deprecation gate.

### D9. Session cookie rotation
Accept a one-time sign-out. Rails 7.0 defaults switch `cookies_serializer` to `:json` and 7.1 switches the key generator to SHA256. Set `config.action_dispatch.cookies_serializer = :hybrid` during 7.0 and remove it at 7.1; the spec only requires "no error, redirected to sign-in", which Devise gives for an unreadable session. No cookie rotator is added.
Alternative: configure `cookies.rotate` to keep sessions. Rejected: extra config to maintain for a volunteer platform where re-login is cheap.

### D10. CI first
GitHub Actions workflow: `ruby/setup-ruby` reading `.ruby-version`, Postgres 16 service, `bin/rails db:schema:load`, `bundle exec rspec`. Added while still on Ruby 2.5 (setup-ruby still ships 2.5) so the baseline is recorded before any version bump. `.travis.yml` deleted.

### D11. API token column drop
One migration: `remove_index :users, :api_token`, `remove_column :users, :api_token`, `remove_column :users, :api_token_valid_until`. Runs after code removal is deployed; on a single host this is the same deploy, which is fine because no code references the columns. Reversible migration with `add_column` for rollback.

## Risks / Trade-offs

- [ActiveAdmin 4 changes DSL for custom index/show arb templates and `config.before_action`] → Read the AA 4 upgrade guide at implementation time; keep the 1.3 → 4 jump in its own commit range with every admin page clicked through; the admin request specs in `spec/controllers/admin/` (if any) are the gate, add `spec/requests/admin/*_spec.rb` smoke tests (index + show per resource, dashboard GET, date-filter POST) before the jump.
- [Formtastic 5 renames or drops inputs used in `_form.html.arb`] → Grep inputs (`as: :` values) before upgrading, map to Formtastic 5 equivalents.
- [Zeitwerk rejects a constant name in `app/concepts` or `app/admin/concepts`] → `zeitwerk:check` at the 6.0 hop; `app/admin` is not an autoload root for AA, confirm `app/admin/concepts` and `app/admin/concerns` are loaded by AA's `load_paths` and not by Zeitwerk, or move them under `app/lib/admin/`.
- [Prod Postgres older than 12] → Check `SELECT version()` on prod before starting; if < 12, the server upgrade is a blocker for the 7.2 → 8.0 hop only, earlier hops still ship.
- [No view/JS coverage; something breaks visibly without a spec failing] → Manual QA checklist per hop (D12 below) and request-spec smoke tests for every GET route added in group 1.
- [Keyword argument semantics in `app/concepts/*/operation.rb` under Ruby 3] → Ruby 2.7 hop surfaces warnings; fix call sites to pass keywords explicitly.
- [Removed stdlib gems on Ruby 3.4: `bigdecimal`, `csv`, `base64`, `mutex_m`, `drb`] → Add to Gemfile when `bundle exec rails` complains; Rails 7.1+ declares most itself.
- [Native extensions (`pg`, `nokogiri`, `sassc`, `bcrypt`) fail on the prod host's OS] → Dockerfile build in CI proves the toolchain; prod host must have the same build deps or deploy the image.
- [Devise `config.secret_key` / `pepper` differences across Devise 4.7 → 4.9] → No pepper is set today; Devise 4.9 keeps bcrypt defaults, so hashes verify unchanged. Covered by the authentication spec scenarios.

### D12. Manual QA checklist (run after each hop, and before deploy)
1. Volunteer: register, confirm, sign in, browse events, load more, opt in to a shift, download `.ics`, view schedule, opt out, edit profile.
2. NGO: register, confirm, admin-confirm, sign in, create event with two shifts (cocoon add/remove), address typeahead, publish, edit with "notify users", block a user, create ongoing event, download event `.ics`.
3. Admin: dashboard both tabs, date filter, each resource index/show/edit, deleted scope, confirm NGO.
4. Mail: open each Devise and app mailer in letter_opener, check premailer inlined CSS.
5. Static pages, language switcher, cookie consent, sitemap/robots.

## Migration Plan

1. Branch `upgrade/rails-8` off `fsw`. Each hop is a merge-able range; nothing deploys until the final hop unless an intermediate hop is wanted in production as a checkpoint (recommended checkpoint: after 6.1 on Ruby 2.7, lowest risk).
2. Before deploy: confirm prod Postgres ≥ 12, prod host has Ruby 3.4 (or deploys the container), build deps for `pg`, `sassc`, `nokogiri`, `bcrypt`.
3. Deploy: `bundle install`, `bin/rails db:migrate` (drops token columns), `bin/rails assets:precompile`, restart Puma 6, re-run `whenever --update-crontab`.
4. Verify: QA checklist D12 on prod, watch logs for `ActionDispatch::Cookies` errors and 500s for one day.
5. Rollback: previous release checkout + `bundle install` + `db:rollback STEP=1` to restore the token columns; sessions are lost either way.

## Open Questions

- Does prod run Ruby from the OS package manager, rbenv, or a container? Affects step 2 of the migration plan only.
- Is `sitemap_generator` actually used (it is in the development group only)? If the sitemap is generated in prod, move the gem to the default group; otherwise drop it. Does not change the task breakdown.
