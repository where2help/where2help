# Upgrade QA log per hop

Each hop reruns the design D12 checklist with the same Playwright script used
for `docs/upgrade-qa-baseline.md` (fresh `db:setup db:populate`, development
env in Docker, letter_opener). Only differences from the baseline are listed.

## Rails 6.0 / Ruby 2.7.8 (D12 items 1 to 3, plus 4 and 5)

All steps match the baseline, no JS errors. Found and fixed during the pass:

- Development boot failed: `bullet` 5.7 rejects Rails 6. Dev-group gems bumped
  (bullet pinned `< 8` until Rails 8, web-console 4, better_errors 2.10,
  letter_opener 1.10, binding_of_caller 1.0).
- Devise mails lost the app mailer layout (no inlined CSS, no header) because
  `Devise::Mailer.layout` ran in an initializer and the class is reloaded under
  Zeitwerk. Moved into `to_prepare`; `spec/mailers/devise_mailer_spec.rb`
  guards it.

## Rails 6.1 / Ruby 2.7.8 (D12 items 1 to 5)

All steps match the baseline, no JS errors; event and shift `.ics` now come
from `icalendar`. Notes:

- `ri_cal` crashed on tzinfo 2 (required by Rails 6.1); replaced here instead
  of in group 11.
- NGO events index: `Shift.filtered_for_ngo` grouped by a select alias, which
  Rails 6.1 `Relation#include?` drops; now grouped by the expression.
- Development only: `db:populate` once failed with "can't replace hash during
  iteration" in `stylesheet_link_tag :email` while concurrent sucker_punch mail
  jobs compiled assets through Sprockets 3. Not reproducible on rerun;
  production serves precompiled assets. Recheck after the Sprockets 4 hop.

This hop is the design's recommended production checkpoint.

## Ruby 3.1.6 / Rails 6.1 (D12 items 1 to 5)

All steps match the baseline, no JS errors. This hop also swaps
formtastic-bootstrap for `Bootstrap3FormBuilder`; every public form's HTML was
compared against the Rails 5.2 rendering (same wrappers, classes, ids, labels,
hints, error markup). Shifts created through the NGO form save with the
selected times; profile edit, ongoing event creation and Devise forms submit.

## Rails 7.0 / Ruby 3.1.6 (D12 items 1 to 5)

All steps match the baseline, no JS errors. Registration passes the
invisible_captcha 2.3 spinner check in the browser. Development boot needed
`listen ~> 3.5`. Precompiled CSS differs from the previous build only in
Bootstrap 3.4.1 / Font Awesome 5.15 rules.

## Rails 7.1 / Ruby 3.1.6, Sprockets 4, CoffeeScript converted (D12 items 1 to 5)

All steps match the baseline, no JS errors, with the six CoffeeScript files
rewritten as plain JS: address typeahead fills lat/lng and approximate
address, a new shift row defaults to the previous shift's end (12:00 to
14:00), event filter select, load more, Leaflet map, home page sticky logo and
anchor smooth scroll, admin dashboard date filter (ActiveAdmin 3.5).

## Rails 7.2 / Ruby 3.4.13, Puma 6 (D12 items 1 to 5)

All steps match the baseline, no JS errors (ActiveAdmin 3.5 with Formtastic 6,
Ransack 5, paranoia 3.1).
