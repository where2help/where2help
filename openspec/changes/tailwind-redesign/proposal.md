# Proposal

## Why

The public where2help UI is built on Bootstrap 3 (2016), jQuery, CoffeeScript-era plugins (typeahead/Bloodhound, iCheck, cocoon) and Turbolinks 5, all unmaintained. After `upgrade-ruby-rails-8` the backend is current but the frontend still ships 2016 CSS and a Node-free Sprockets pipeline that Rails no longer defaults to. Replacing it with Tailwind, Propshaft and importmap on Rails 8 modernises the look, removes the last abandoned frontend dependencies, and gives Fonds Soziales Wien a cleaner volunteer and NGO experience. A visual design will be supplied by the project owner; this change implements it.

## What Changes

- Asset pipeline: Sprockets 4 + `sassc-rails` → Propshaft + `tailwindcss-rails` + `importmap-rails`. No Node at build or runtime. `bootstrap-sass`, `font-awesome-sass`, `flag-icons-rails`, `momentjs-rails`, `jquery-rails`, `turbolinks`, `cocoon`, `leaflet-rails` gems removed; Leaflet pinned via importmap/CDN or vendored.
- All public views (events, shifts, ongoing events, schedule, NGO event and ongoing event CRUD, blocking, Devise pages for both scopes, static pages, home, nav, footer, flash, mailer layout) re-marked-up with Tailwind utility classes following the pasted design. Same routes, same controller actions, same i18n keys.
- JavaScript rewritten as Stimulus controllers (via `stimulus-rails`) and Turbo (`turbo-rails`) replaces Turbolinks: address autocomplete against the Wien OGD address service, nested shift fields add/remove with "copy previous shift" defaulting, Leaflet map on event show, event filter select, home page smooth scroll and sticky-logo state, admin dashboard stays as delivered by ActiveAdmin 4.
- Load-more pagination (`index.js.erb`, `show.js.erb`, `schedule.js.erb`) replaced by Turbo Frames or Turbo Streams; `.js.erb` templates deleted.
- Custom checkboxes (iCheck) and custom selects (`jquery.fs.selecter`, `jquery.fs.stepper`) replaced by styled native inputs.
- `Bootstrap3FormBuilder` (introduced in `upgrade-ruby-rails-8`) replaced by a `TailwindFormBuilder` used by every public form.
- Flag icons for the language switcher and Font Awesome icons replaced by inline SVG (Heroicons or the pasted design's icon set).
- Email templates restyled with inline-safe CSS via premailer, matching the new palette and the FSWSans font fallback.
- **BREAKING** for forks of the open-source repo: every stylesheet and view changes; downstream customisations do not merge.

## Capabilities

### New Capabilities
- `frontend-assets`: how CSS and JS are built and served (no Node, no Sprockets, importmap, cache-busting, fonts), and the external third-party scripts the page loads.
- `public-ui`: layout, navigation, responsiveness, accessibility and theming guarantees for every page outside `/admin`.
- `ngo-event-editing`: the NGO event form behaviours (nested shifts, shift defaults, address autocomplete with coordinates, approximate address) that currently live in jQuery.
- `volunteer-event-browsing`: event list filtering, load-more pagination, event detail map, schedule view behaviours volunteers rely on.

### Modified Capabilities
- `authentication`: Devise pages for users and NGOs are restyled; the sign-in, registration, confirmation, password and unlock flows keep their behaviour but the requirement on "separate pages" gains an accessibility and responsiveness constraint. (Delta against the spec created by `upgrade-ruby-rails-8`; that change must be archived first.)

## Impact

- `Gemfile`: remove `sassc-rails`, `bootstrap-sass`, `font-awesome-sass`, `flag-icons-rails`, `momentjs-rails`, `jquery-rails`, `turbolinks`, `cocoon`, `leaflet-rails`, `terser`; add `propshaft`, `tailwindcss-rails`, `importmap-rails`, `turbo-rails`, `stimulus-rails`.
- `app/assets/stylesheets/**` (15 files, 837 lines) and `vendor/assets/**` (bootflat, breakpoint-sass, sassy-maps, typeahead, icheck, jquery.fs.*) deleted; replaced by `app/assets/tailwind/application.css` and a small `app/assets/stylesheets/email.css`.
- `app/assets/javascripts/**` deleted; `app/javascript/application.js`, `app/javascript/controllers/*_controller.js` added; `config/importmap.rb` added.
- Every file under `app/views/` except `admin/` and `api/` (already gone) changes. `app/helpers/*` navigation, flash, progress bar and load-more helpers change markup.
- `app/views/layouts/application.html.erb`: `javascript_importmap_tags`, `stylesheet_link_tag "tailwind"`, `turbo` meta tags, cookie consent re-init moves from `turbolinks:load` to `turbo:load`.
- `config/initializers/assets.rb` precompile list removed (Propshaft serves everything under `app/assets`).
- `spec/`: controller specs asserting `render_template` keep working; new system specs (Capybara + cuprite or selenium) are introduced for the four JS behaviours since no JS coverage exists today.
- Production: `bin/rails assets:precompile` now runs the Tailwind standalone binary shipped by `tailwindcss-ruby`; the host needs no Node. The Leaflet and OGD address API remain external calls from the browser.
- Open source consumers: README frontend section rewritten.
