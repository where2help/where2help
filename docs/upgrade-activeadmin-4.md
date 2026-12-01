# ActiveAdmin 4 / Formtastic input mapping

Inventory for task 10.1 of `openspec/changes/upgrade-ruby-rails-8`. Source:
`grep -rn "as:" app/admin app/views/admin` (6 matches) plus every
`input`/`inputs`/`status_tag` call in `app/views/admin/*/_form.html.arb`,
`app/views/admin/*/_show.builder` and `app/admin/resources/*.rb`.

## Status (2026-12-01)

ActiveAdmin 4 has only prereleases on rubygems (latest `4.0.0.beta23`); no
4.0.0 final exists. The branch runs **ActiveAdmin 3.5.2** with Formtastic 6 and
Ransack 5, which supports Rails 7.2 and 8.0 (`railties >= 6.1`). The ActiveAdmin
4 tasks (10.2 to 10.4 admin Tailwind build, 10.8) are waiting on a decision
whether a beta is acceptable for the production admin.

## Explicit `as:` options

| File | Call | Formtastic 5/6 input | Notes |
|---|---|---|---|
| `app/views/admin/users/_form.html.arb:9` | `input :locale, as: :select, collection: Ngo.locales.keys, include_blank: false` | `SelectInput` | unchanged |
| `app/views/admin/ngos/_form.html.arb:6` | `input :locale, as: :select, collection: Ngo.locales.keys, include_blank: false` | `SelectInput` | unchanged |
| `app/views/admin/users/_form.html.arb:12` | `f.input :abilities, as: :check_boxes` | `CheckBoxesInput` | unchanged |
| `app/views/admin/users/_form.html.arb:16` | `f.input :languages, as: :check_boxes` | `CheckBoxesInput` | unchanged |
| `app/views/admin/ngos/_form.html.arb:11` | `c.input :email, as: :email` | `EmailInput` | unchanged |
| `app/views/admin/users/_show.builder:11` | `row :admin, as: :status_tag` | not Formtastic: ActiveAdmin `attributes_table` row option | ActiveAdmin 4 still supports `as: :status_tag`? Check on upgrade; fallback `row(:admin) { \|u\| status_tag u.admin }` |

## Inferred inputs (no `as:`)

All infer from the column type and map to the same Formtastic 5/6 classes:

- string columns (`name`, `description`, `name_en`, `name_de`, `email`,
  `first_name`, `last_name`, `phone`, contact `street`, `zip`, `city`):
  `StringInput` / `EmailInput` / `PhoneInput` by name
- boolean `admin`: `BooleanInput`
- nested `inputs ... for: [:contact, ...]` on the NGO form: `semantic_fields_for`, unchanged

## Other admin markup to recheck on ActiveAdmin 4

- `status_tag "LOCKED", class: "red"` (`users/_show.builder:5`): ActiveAdmin 4 status tags are Tailwind-styled; the `red` class needs a Tailwind equivalent.
- `status_tag(ngo.status)` / `status_tag(Event.human_attribute_name(...))`: fine.
- Dashboard date filter: `input type: "text", class: "datepicker"` relied on jQuery UI's datepicker, which ActiveAdmin 4 drops; switch to `type: "date"`. The submit handler is plain `fetch` since task 10.4, so it no longer needs jQuery or rails-ujs.
- `config.site_title_image = "admin/logo.svg"` and `app/assets/stylesheets/active_admin.scss` are Sprockets-based and get replaced by the ActiveAdmin 4 Tailwind build.
