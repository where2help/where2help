# Upgrade QA baseline (Ruby 2.5.1 / Rails 5.2.4.2)

Run on 2026-12-01 against the `upgrade` branch before any version bump
(commit 3e4bdab), development env in Docker (`ruby:2.5.1`, Postgres 16),
seeded with `db:seed db:populate`. Driven with Playwright (headless Chromium),
mail via letter_opener. Checklist: design D12 in
`openspec/changes/upgrade-ruby-rails-8/design.md`.

Automated suite at this point: 445 examples, 0 failures, 2 pending (three
runs, random order).

## 1. Volunteer

| Step | Result |
|---|---|
| Register (invisible_captcha honeypot + 4s delay) | OK, confirmation mail sent |
| Confirm via mailed link | OK |
| Sign in | OK, lands on events index |
| Browse events, "Mehr anzeigen" (load more) | OK, 25 → 50 events |
| Filter select | OK, navigates to `/events?filter=available` |
| Event show, Leaflet map | OK, tiles load |
| Opt in to a shift | OK |
| Download shift `.ics` | OK, `text/calendar`, VEVENT + VALARM |
| Schedule lists the shift | OK |
| Opt out (confirm dialog) | OK, back to schedule |
| Edit profile (phone, current password) | OK, saved |
| JS errors | none |

## 2. NGO

| Step | Result |
|---|---|
| Register with nested contact fields | OK, confirmation + admin "Neue NGO" mail sent |
| Confirm email via link | OK |
| Admin confirm (batch action on NGOs index) | OK, `admin_confirmed_at` set, "Account wurde bestätigt" mail |
| Sign in | OK |
| New event: address typeahead (data.wien.gv.at) | OK, 1 suggestion; lat/lng and approximate address ("7. Bezirk, Wien") filled |
| Add shift (cocoon) | OK, second shift defaults to previous end (12:00 → 14:00) |
| Remove unsaved shift | OK, 3 → 2 |
| Create event | OK |
| Publish | OK, `published_at` set |
| Edit with "notify users" | OK, "Einsatz wurde geändert" mail sent |
| Block a participating volunteer | OK, listed on `/ngos/blocking` |
| Create ongoing event | OK |
| Download event `.ics` | OK, one VEVENT with VALARM |
| JS errors | none |

## 3. Admin

| Step | Result |
|---|---|
| Dashboard, "Statistik gesamt bisher" tab | OK |
| "In definiertem Zeitraum" tab, date filter (AJAX) | OK, fields updated in place with report timestamp |
| Index / show / edit / deleted scope for ngos, users, abilities, languages, ongoing_event_categories | all 200 |
| Index / show / deleted scope for events, ongoing_events (no edit action) | all 200 |
| Edit NGO and save | OK, redirects to show |
| JS errors | none |

## 4. Mail

- letter_opener: every mail sent above has a rich part with inlined `style=`
  attributes (premailer) and a plain part.
- `/rails/mailers`: all 8 previews render (admin/new_ngo, ngo/admin_confirmed,
  ngo/ongoing_event_opt_in, user/event_updated, user/ongoing_event_destroyed,
  user/ongoing_event_updated, user/shift_destroyed, user/shift_updated).

## 5. Static pages

- `/`, `/terms_and_conditions`, `/barrier_free`, `/privacy`, `/how_to`,
  `/robots.txt`: 200.
- Language switcher: `?locale=en` renders English home page.
- Cookie consent (legalweb popup): shows on first visit, "Nichts akzeptieren"
  dismisses it.
- No sitemap is served (`/sitemap.xml.gz` 404); `sitemap_generator` is only in
  the development group. See design Open Questions.

## Pre-existing issues found

1. **Fixed in this branch:** `Event#ends_at` returned the last shift's
   `starts_at`, so event `.ics` DTEND was wrong and `event_spec` failed.
2. **Fixed in this branch:** `NgoDecorator` lived in
   `app/admin/concepts/ngo/decorator.rb` and was only loaded by an explicit
   `require` in the admin NGO index view; the admin NGO show page raised
   `NameError` in development/test unless the index had been rendered first
   (production eager-loads, so it was hidden there). Moved to
   `app/decorators/ngo_decorator.rb`.
3. Devise mails are sent from
   `please-change-me-at-config-initializers-devise@example.com`
   (`config.mailer_sender` never set). Not changed by the upgrade; worth fixing
   separately if production does not override it.
4. Spec drift, corrected in the OpenSpec specs: non-admins hitting `/admin` are
   redirected to `/`, not the sign-in page; Devise runs with
   `lock_strategy = :none`, so there is no failed-attempt lockout and no unlock
   pages, locking is admin-only.
5. The "Mehr anzeigen" filter and other links append `?locale=de` to every URL
   (`default_url_options`); expected, noted for request specs.
