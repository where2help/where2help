# Design

## Context

See proposal.md - Why. Starts from the archived state of `upgrade-ruby-rails-8`: Ruby 3.4, Rails 8.0, Sprockets 4 + `sassc-rails`, Bootstrap 3 markup, jQuery + Turbolinks, 6 plain-JS files converted from CoffeeScript, `Bootstrap3FormBuilder` for the 15 public forms, ActiveAdmin 4 with its own Tailwind build under `/admin`.

Frontend inventory being replaced:

| Piece | Today | Lines / count |
|---|---|---|
| Stylesheets | 15 SCSS partials + `bootflat`, `breakpoint-sass`, `sassy-maps` in `vendor/` | 837 app lines |
| Views | ~100 ERB files outside `admin/` | all change |
| JS | `events.js` (cocoon defaults, typeahead, filter), `home.js` (smooth scroll, sticky logo), `shifts.js` (Leaflet), `cable.js` (gone) | ~150 lines |
| `.js.erb` | `events/index`, `ongoing_events/index`, `schedules/show`, `shifts/schedule` | 4 load-more responses |
| Vendor JS | typeahead.bundle, icheck, jquery.fs.selecter, jquery.fs.stepper | replaced |
| Helpers emitting markup | `navigation_for`, `flash_messages`, `load_more_*_btn`, progress bar partial, `calendar_icon` | change |
| Fonts | FSWSans Regular/Medium/Bold woff, Open Sans from Google Fonts | self-host FSWSans only |
| Third party | legalweb.io cookie consent (re-init on navigation), OSM tiles, Wien OGD address API | keep |

No JS or view test coverage exists; controller specs assert templates and redirects only.

## Goals / Non-Goals

**Goals:**
- Rails 8 default frontend stack: Propshaft, importmap, Turbo, Stimulus, `tailwindcss-rails`. Zero Node.
- Implement the pasted visual design faithfully; where the design is silent, use Tailwind defaults and the spec's accessibility and responsiveness rules.
- Every JS behaviour becomes a small Stimulus controller with a system spec.
- Progressive enhancement: filter, load-more and anchors work without JS.

**Non-Goals:**
- Changing routes, controller actions, params, mailers' content, or business rules in `app/concepts`.
- Admin UI (ActiveAdmin 4 ships its own Tailwind; left alone).
- Dark mode, unless the pasted design specifies it.
- Replacing Devise views with custom auth flows.
- A component library (ViewComponent, Phlex). Partials are enough at this size.

## Visual design (PENDING: owner will paste the design)

This section is filled in when the design arrives. It must record, so that tasks 3 to 7 can be executed without further questions:

- Colour tokens (primary, secondary, surface, text, success/warning/danger) → `@theme` values in `app/assets/tailwind/application.css`.
- Type scale and font roles (FSWSans weights per heading level and body).
- Spacing / radius / shadow scale.
- Component inventory with a reference per screen: nav (desktop + mobile), footer, flash, buttons (primary/secondary/destructive/link), form field + error + hint, card / list row for events and shifts, progress indicator, calendar date badge, filter control, load-more control, pagination, map frame, empty state, modal or inline confirmation for opt-in, static page typography.
- Screens covered by the design: home, events index, event show, shift show/opt-in, ongoing events index/show, schedule, NGO events index/form/show, NGO ongoing events, NGO blocking, sign-in/registration for both scopes, static pages, email.
- Icon set and logo variants.
- Anything the design changes about information architecture (e.g. merged nav items). Changes that alter behaviour must be reflected back into the specs before implementation.

Until this section is complete, tasks 1 and 2 (pipeline and form builder) can proceed; tasks 3 onward are blocked.

## Decisions

### D1. Propshaft + importmap + tailwindcss-rails, no bundler
Rails 8 defaults. `tailwindcss-rails` v4 ships the standalone Tailwind binary via `tailwindcss-ruby`, so `assets:precompile` needs only Ruby. Importmap pins `@hotwired/turbo-rails`, `@hotwired/stimulus`, and `leaflet` (vendored into `vendor/javascript/` with `bin/importmap pin leaflet --download`, so no runtime CDN script).
Alternative: jsbundling/cssbundling with esbuild. Rejected: adds Node to build and prod host for ~200 lines of JS.

### D2. Turbo Drive replaces Turbolinks; cookie consent re-init on `turbo:load`
The legalweb script appends overlay markup to `<body>`, which Turbo replaces on every visit. Keep the existing re-init pattern, listening on `turbo:load`. Mark the legalweb `<link>` and `<script>` with `data-turbo-track="reload"` so a changed consent script forces a full reload.

### D3. Load-more via Turbo Frames
Each list is wrapped in `<turbo-frame id="events-list">`; the "load more" control is a normal link to `?page=N` with `data-turbo-frame="events-list"` and `data-turbo-action="advance"` omitted (URL unchanged per spec). The controller actions render the same HTML template; the frame response includes the appended page and the next control. The 4 `.js.erb` templates are deleted and `respond_to` branches removed. Grouped-by-date headings: the partial renders date headings only for dates not already present, decided server-side by passing `last_date` (the existing helper already does this).
Alternative: Turbo Streams `append`. Rejected: Frames give the no-JS fallback for free (plain link to a full page).

### D4. Stimulus controllers, one per behaviour
- `nested-form` controller: template `<template data-nested-form-target="template">` with `NEW_RECORD` placeholder, add/remove actions, `_destroy` hidden field toggle for persisted rows, "copy previous" default logic ported from `events.js` operating on the time inputs (see D6).
- `address-autocomplete` controller: debounced (300ms) `fetch` to the OGD service, renders `role="listbox"` suggestions, keyboard handling, writes lng/lat/approximate-address targets, derives postal code from district. Replaces typeahead/Bloodhound (which also pre-filled coordinates from the first result on every keystroke; the new controller fills them only on selection or when exactly one result remains, to avoid stale coordinates).
- `map` controller: Leaflet init from `data-map-lat/lng-value`, dragging gated on hover as today, disconnect() removes the map on Turbo navigation.
- `filter` controller: `change` → `Turbo.visit(url with ?filter=)`.
- `smooth-scroll` controller on the home nav: `scrollIntoView({behavior: "smooth"})`, native anchor fallback.
- `sticky-logo` controller: IntersectionObserver on the hero logo toggles a class on the nav brand; replaces the scroll handler.
- `dismiss` controller for flash.

### D5. `TailwindFormBuilder`
A `ActionView::Helpers::FormBuilder` subclass in `app/form_builders/` wrapping each field in the design's field component (label, control, hint, error list) with Tailwind classes; `fields_for` support for nested shifts and NGO contact. Used by all public `form_with` calls; `Bootstrap3FormBuilder` deleted. Devise views are regenerated (`rails g devise:views users ngos`) and re-marked-up with the builder.

### D6. Native date/time inputs for shifts
Replace the Formtastic `starts_at`/`ends_at` multi-select (8 selects per shift, the reason the old defaulting JS indexed `selects[3]`, `selects[8]`) with `<input type="date">` + `<input type="time" step="900">` pairs, combined server-side into `starts_at`/`ends_at` in Vienna time by a small attribute setter on `Shift` (or a form object). Quarter-hour step is native. The defaulting controller then does date math on ISO strings instead of select indices.
Alternative: keep multi-selects. Rejected: poor on mobile, ugly to style, brittle JS.

### D7. Icons
Inline SVG via a `icon(name)` helper reading `app/assets/images/icons/*.svg` (Heroicons unless the design ships its own set). Flag icons for the language switcher replaced by text labels "DE / EN" (better for accessibility; flags do not represent languages) unless the design insists on flags.

### D8. Email
`email.css` rewritten as plain CSS using the design tokens as literal values (premailer inlines it; Tailwind utilities are not usable in email markup). Mailer layout keeps `stylesheet_link_tag :email`; Propshaft serves it. Fallback font stack since FSWSans web fonts are not reliably loaded by mail clients.

### D9. Testing strategy
Add `capybara` + `cuprite` system specs (headless Chrome, no Selenium/Java) for: nested shift add/remove/defaults, address autocomplete (OGD stubbed with WebMock fixtures), load more, map container presence, filter navigation, flash dismiss. Add `axe-core-rspec` for the accessibility scenarios. Request specs cover Turbo Frame responses (`Turbo-Frame` header → partial layout). Visual regression is manual against the pasted design; no screenshot diff tooling.

### D10. Cut-over
Done on a branch in one PR series; the public UI is replaced wholesale, not page by page, because the layout, nav and form builder are shared. Intermediate commits keep the suite green but may render mixed Bootstrap/Tailwind pages; nothing deploys until the final QA pass.

## Risks / Trade-offs

- [Design arrives incomplete or changes behaviour (e.g. merges volunteer/NGO sign-in)] → The pending section above lists exactly what is needed; behaviour changes go back into specs before tasks 3+ start.
- [Native `<input type="time">` UX differs across browsers; Safari desktop shows a text-like field] → Acceptable; validate format server-side and show the error through the form builder.
- [OGD address API has no CORS issues today because typeahead already calls it from the browser; `fetch` behaves the same] → Confirm `Access-Control-Allow-Origin` with a curl in task 5.1 before building; fall back to a tiny server-side proxy action if it is missing.
- [Turbo Drive breaks legalweb consent or Leaflet on back/forward cache] → `data-turbo-track="reload"` on vendor scripts; map controller `disconnect()` destroys the Leaflet instance; test back/forward in system specs.
- [Tailwind content scanning misses classes built dynamically in helpers] → Helpers emit full class strings; add `@source` for `app/helpers` and `app/form_builders` in `application.css`.
- [Premailer + Tailwind] → Email uses hand-written CSS (D8), not Tailwind.
- [No coverage of current visual behaviour to compare against] → Record screenshots of every screen from the Bootstrap version before starting (task 0.2) as the "before" reference.
- [Forks of the open-source repo diverge] → Call out in the changelog and README; unavoidable.

## Migration Plan

1. Branch `redesign/tailwind` off the archived upgrade state.
2. Tasks 1 and 2 (pipeline, form builder, Turbo/Stimulus skeleton) while design is pending.
3. Fill the Visual design section; reconcile specs if needed.
4. Tasks 3 to 8 screen group by screen group; suite and system specs green at each commit.
5. Full manual QA against the design on staging; axe audit; third-party request audit.
6. Deploy: `bin/rails assets:precompile` (Tailwind binary downloads on first `bundle install` via `tailwindcss-ruby`, so the host needs outbound HTTPS at install time or a vendored binary), restart. No DB migration (unless D6 adds a form object only; no schema change).
7. Rollback: previous release; assets are fingerprinted so old and new can coexist in `public/assets`.

## Open Questions

- Does the host allow outbound HTTPS during `bundle install` for the Tailwind binary download, or must the platform-specific `tailwindcss-ruby` gem be vendored? Deploy-only concern.
- Are the `landing_page/*` hero images reused by the new design or replaced? Asset-only, no behaviour change.
