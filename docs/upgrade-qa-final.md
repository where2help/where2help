# Upgrade QA, final (Ruby 3.4.13 / Rails 8.0.5)

Run on 2026-12-01 on branch `upgrade` with the same Playwright script as
`docs/upgrade-qa-baseline.md` (development env in Docker, fresh
`db:setup db:populate`, letter_opener). Per-hop results are in
`docs/upgrade-qa-hops.md`; the production deploy rehearsal is in
`docs/upgrade-deploy.md`.

Automated suite: 448 examples, 0 failures, 2 pending (pre-existing), with
deprecations raised as errors.

## 1. Volunteer: matches baseline

Register (invisible_captcha), confirm, sign in, load more (25 → 50), filter
select, event map (tiles and marker icon), opt in, shift `.ics`
(VEVENT + VALARM), schedule, opt out, edit profile. No JS errors.

## 2. NGO: matches baseline

Register with contact fields, confirm, admin confirm, sign in, address
typeahead (lat/lng and "7. Bezirk, Wien"), add shift (defaults 12:00 to
14:00), remove shift, create, publish, edit with "notify users", block a
volunteer, blocking list, create ongoing event, event `.ics`. No JS errors.

## 3. Admin: matches baseline (ActiveAdmin 3.5.2)

Dashboard, date filter (now `fetch`), index/show/edit/deleted scope for all
seven resources, NGO edit, batch confirm. No JS errors.

## 4. Mail: matches baseline

Every mail sent during the run has inlined CSS (premailer), including the
Devise mails; all 8 mailer previews render.

## 5. Static pages: matches baseline

`/`, terms, barrier free, privacy, how-to, robots.txt, `?locale=en`, cookie
consent, home page sticky logo and anchor smooth scroll.

## Open items

- Production Postgres version and Ruby 3.4 on the host (tasks 13.1, 13.2).
- CI on GitHub Actions: first run happens with the pull request.
- ActiveAdmin 4: beta-only, not applied (see `docs/upgrade-activeadmin-4.md`).
