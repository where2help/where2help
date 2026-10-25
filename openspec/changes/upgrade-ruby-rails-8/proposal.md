# Proposal

## Why

where2help runs on Ruby 2.5.1 and Rails 5.2.4, both end-of-life for years, with no security patches, a dead Travis CI, and several abandoned gems (`formtastic-bootstrap`, `ri_cal`, `rails_12factor`, Ruby Sass). The platform is in production for Fonds Soziales Wien and open source, so it must be deployable on a current OS, Postgres and Ruby. Upgrading now keeps the existing RSpec suite, Devise password hashes and Postgres schema intact, and is the prerequisite for the Tailwind redesign tracked in the separate `tailwind-redesign` change.

## What Changes

- Ruby 2.5.1 → 3.4, Bundler 1.17 → 2.x, Dockerfile and `.ruby-version` updated.
- Rails 5.2 → 8.0, stepping through 6.0, 6.1, 7.0, 7.1, 7.2 with `rails app:update` and `config.load_defaults` bumped at each hop, Zeitwerk autoloading for `app/concepts` and `app/services`.
- ActiveAdmin 1.3 → 4.x (Tailwind-based admin UI, Formtastic 5). Admin keeps the same resources, dashboard statistics and soft-delete handling; look and feel changes to ActiveAdmin 4 defaults.
- **BREAKING**: Remove API v1 (`/api/v1/*`, token auth, jbuilder views, request specs) and drop `users.api_token` / `users.api_token_valid_until`. Decision taken: no mobile client exists.
- Remove unused ActionCable wiring (`app/channels`, `cable.yml`, `cable.coffee`, Redis prod dependency) and unused OmniAuth callback controllers.
- Replace `ri_cal` with `icalendar` for shift and event calendar export, same fields.
- Replace `formtastic-bootstrap` (abandoned, Formtastic 3 only) with Formtastic 5 for admin and plain Rails form builders for NGO and volunteer forms. Bootstrap 3 markup is kept so the public UI looks the same until `tailwind-redesign`.
- Replace `rails_12factor`, `spring`, `coffee-rails` (6 CoffeeScript files → plain JS), Ruby `sass` gem → `sassc-rails`, Sprockets 3 → 4 with `manifest.js`. Public asset pipeline otherwise unchanged (Sprockets, jQuery, Bootstrap 3, Turbolinks).
- Bump all remaining gems: Devise 4.9, Puma 6, `paranoia` 3, `kaminari`, `cocoon`, `premailer-rails`, `invisible_captcha`, `whenever`, `sucker_punch`, `rails-i18n` 8, `rspec-rails` 7, `factory_bot_rails` 6, `shoulda-matchers` 6, drop `database_cleaner` for transactional fixtures.
- **BREAKING** (one-time): session cookies are re-signed with Rails 7+ defaults, so every logged-in user and NGO is signed out once at deploy. Password hashes are unchanged.
- Replace dead Travis config with GitHub Actions running the RSpec suite against Postgres 16.

## Capabilities

### New Capabilities
- `runtime-platform`: supported Ruby, Rails and Postgres versions, continuous integration, container build. Owns "the app boots and its suite passes on the supported stack".
- `authentication`: volunteer and NGO sign-in behaviour that must survive the upgrade: existing credentials keep working, sessions reset once, lockable/confirmable flows unchanged.
- `calendar-export`: iCalendar download for a shift or an event, with the fields clients rely on.
- `admin-interface`: administrator access, resources, dashboard statistics and soft-deleted record handling.
- `token-api`: declares the removal of the `/api/v1` token-authenticated API and what callers receive instead.

### Modified Capabilities
<!-- none: openspec/specs is empty, this is the first change -->

## Impact

- `Gemfile`, `Gemfile.lock`, `.ruby-version`, `Dockerfile`, `.travis.yml` (deleted), new `.github/workflows/ci.yml`.
- `config/application.rb`, `config/environments/*`, `config/initializers/*` (new framework defaults, Zeitwerk, Sprockets 4 manifest, ActiveAdmin 4 setup), `config/routes.rb`, `config/cable.yml` (deleted).
- `app/controllers/api/**`, `app/views/api/**`, `spec/requests/api/**`, `app/channels/**`, `app/controllers/{users,ngos}/omniauth_callbacks_controller.rb` deleted. `app/models/user.rb` loses `has_secure_token :api_token`. New migration drops two columns and one index.
- `app/services/ical_file.rb` rewritten on `icalendar`; `spec/services/ical_file_spec.rb` extended with output assertions.
- `app/admin/**` (14 files), `app/views/admin/**` (arb/builder templates), `app/assets/stylesheets/active_admin.scss`, `app/assets/javascripts/active_admin*` adapted to ActiveAdmin 4 + Formtastic 5. `lib/formtastic-bootstrap/**` deleted.
- 15 views using `semantic_form_for` outside admin move to `form_with` keeping Bootstrap 3 classes.
- `app/assets/javascripts/**/*.coffee` → `.js`, `app/assets/config/manifest.js` added.
- `app/concepts/*/operation.rb` keyword-argument call sites checked for Ruby 3 semantics; `update_attributes` → `update` in 3 places.
- Production: Postgres server must be 12+ (Rails 8 floor). Verify prod version before deploy. Redis no longer required.
- Open source consumers: README install steps and Docker instructions change.
