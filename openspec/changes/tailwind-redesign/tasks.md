# Tasks

## 0. Prerequisites

- [ ] 0.1 Confirm `upgrade-ruby-rails-8` is archived and `openspec/specs/authentication/spec.md` exists; verify `openspec validate tailwind-redesign` shows no "target spec does not exist" note
- [ ] 0.2 Capture "before" screenshots of every public screen listed in design - Visual design at 375px and 1280px into `docs/redesign/before/`; verify one file per screen and width exists
- [ ] 0.3 Receive the pasted design, fill design.md - Visual design section completely, and update specs for any behaviour change it implies; verify `openspec validate tailwind-redesign` passes and the section has no remaining "PENDING" marker

## 1. Asset pipeline

- [ ] 1.1 Add `propshaft`, `tailwindcss-rails`, `importmap-rails`, `turbo-rails`, `stimulus-rails`; remove `sprockets-rails`, `sassc-rails`, `terser`; run the three installers; verify `bin/rails assets:precompile` succeeds with `node` absent from PATH and the suite still boots
- [ ] 1.2 Move FSWSans woff files under `app/assets/fonts`, declare `@font-face` with `font-display: swap` in `app/assets/tailwind/application.css`, remove the Google Fonts link; verify a page load makes no request to `fonts.googleapis.com` and renders FSWSans
- [ ] 1.3 Replace `javascript_include_tag`/`stylesheet_link_tag` in `layouts/application.html.erb` with `stylesheet_link_tag "tailwind"`, `javascript_importmap_tags`, remove `action_cable_meta_tag`; switch cookie consent re-init to `turbo:load` with `data-turbo-track="reload"`; verify consent popup appears after a Turbo navigation in browser
- [ ] 1.4 Pin and vendor Leaflet via `bin/importmap pin leaflet --download`, add Leaflet CSS to the Tailwind entry; verify `vendor/javascript/leaflet.js` exists and the import map resolves it with no console error
- [ ] 1.5 Add `@source` entries for `app/helpers`, `app/form_builders`, `app/views` in `application.css`; verify a class used only in a helper appears in the compiled CSS
- [ ] 1.6 Delete `app/assets/stylesheets/**` except `email.css`, `vendor/assets/**`, `app/assets/javascripts/**`, `app/assets/config/manifest.js`, `config/initializers/assets.rb` precompile additions, and the removed gems (`bootstrap-sass`, `font-awesome-sass`, `flag-icons-rails`, `momentjs-rails`, `jquery-rails`, `turbolinks`, `cocoon`, `leaflet-rails`); verify `bundle install`, `assets:precompile` and `bundle exec rspec` pass (views may look unstyled at this point)
- [ ] 1.7 Add `capybara`, `cuprite`, `axe-core-rspec`, `webmock` to the test group and a `spec/system/smoke_spec.rb` that visits the home page headless; verify it passes in CI (add Chrome to the GitHub Actions job)

## 2. Form builder and shared components

- [ ] 2.1 Create `app/form_builders/tailwind_form_builder.rb` (label, text/email/password/number/textarea/select/checkbox/radio, date and time inputs, hint, inline errors, `fields_for` passthrough) with unit specs rendering each field type; verify specs assert label association and error rendering
- [ ] 2.2 Add `icon(name)` helper rendering inline SVG from `app/assets/images/icons/`, import the design's icon set (Heroicons if unspecified); verify helper spec renders an `<svg>` with `aria-hidden="true"` and raises on unknown name
- [ ] 2.3 Rebuild `navigation_for`, `flash_messages`, footer, skip link, language switcher partials with Tailwind per the design, with a `dismiss` Stimulus controller for flash; verify system spec: signed-out, volunteer and NGO navs show the items listed in public-ui spec and flash dismisses
- [ ] 2.4 Rebuild progress bar partial and `calendar_icon` per design; verify view specs render "4 / 10" text, a 40%-wide bar and the opted-in marker
- [ ] 2.5 Delete `Bootstrap3FormBuilder`; verify no references remain (`grep -rn Bootstrap3FormBuilder app spec` empty)

## 3. Home and static pages

- [ ] 3.1 Re-mark-up `pages/home.html.erb`, `how_to`, `terms_and_conditions`, `privacy`, `barrier_free`, `_terms_and_conditions` partial; add `smooth-scroll` and `sticky-logo` Stimulus controllers; verify system spec that "help now" scrolls to the section and anchor works with JS disabled
- [ ] 3.2 Run axe on home and each static page; verify no serious/critical violations
- [ ] 3.3 Compare against design at 375px and 1280px, store screenshots in `docs/redesign/after/`; verify no horizontal overflow (`document.documentElement.scrollWidth <= innerWidth` in the system spec)

## 4. Volunteer browsing

- [ ] 4.1 Wrap event, ongoing event, shift schedule and personal schedule lists in Turbo Frames; convert `load_more_*_btn` helpers to frame-targeted links; delete the four `.js.erb` templates and `respond_to :js` branches; verify request specs with `Turbo-Frame` header return the frame partial and a plain GET returns the full page
- [ ] 4.2 Re-mark-up `events/index`, `_event`, `_grouped_events`, `events/show`, `ongoing_events/*`, `shifts/*`, `schedules/*` with Tailwind per design; add `filter` controller; verify system specs: filter navigates to `?filter=available`, load-more appends next page under date headings and removes the control on the last page, works with JS disabled
- [ ] 4.3 Add `map` Stimulus controller for `events/show` and `shifts/show`; verify system spec that a `.leaflet-container` with one marker exists for an event with coordinates and no map container for one without
- [ ] 4.4 Opt-in/opt-out confirmation pages (`shifts/opt_in`, `ongoing_events/opt_in`) per design; verify controller specs green and system spec shows "opted in" and incremented progress after confirming
- [ ] 4.5 Run axe on events index, event show, shift opt-in, schedule; verify no serious/critical violations; store after-screenshots

## 5. NGO event editing

- [ ] 5.1 Verify CORS on `https://data.wien.gv.at/daten/OGDAddressService.svc/GetAddressInfo` with a browser `fetch` from the dev host; record the result in design.md; if missing, add `Ngos::AddressLookupsController#index` proxy with a request spec
- [ ] 5.2 Add date + time native inputs for shifts: `Shift#starts_at_date/starts_at_time/ends_at_date/ends_at_time` virtual attributes combining in `Time.zone`; permit them in `Ngos::EventsController`; verify model spec that 2026-05-01 + 09:45 yields `starts_at` 09:45 Vienna and that `minute_step` quarter-hour values round-trip
- [ ] 5.3 Add `nested-form` Stimulus controller with template, add/remove, `_destroy` toggle and "copy previous shift" defaults (consecutive shift, midnight rollover); re-mark-up `ngos/events/_form`, `_shift_fields`; verify system specs for add, remove unsaved, remove persisted (shift destroyed email enqueued), consecutive default 12:00 to 15:00, rollover 23:00 to 02:00 next day
- [ ] 5.4 Add `address-autocomplete` Stimulus controller (debounce, listbox, keyboard, lng/lat/approximate address, postal code derivation, error fallback); verify system specs with WebMock-stubbed OGD responses for select suggestion, keyboard selection, derived postal code "1070, ", and service error leaving the typed text
- [ ] 5.5 Re-mark-up `ngos/events/index|show|_event|_buttons|_shift`, `ngos/ongoing_events/*`, `ngos/blocking/index`, NGO headers and nav per design; verify controller specs green and after-screenshots stored
- [ ] 5.6 Run axe on NGO event form (with two shift rows) and NGO events index; verify no serious/critical violations

## 6. Authentication pages

- [ ] 6.1 Regenerate Devise views for `users` and `ngos` scopes and re-mark-up with `TailwindFormBuilder` per design, including `_profile_checkboxes`, `_contact_fields`, `_ngo_fields`, `shared/_links`, headers; verify controller specs green and each page heading names its scope and links to the other scope's sign-in
- [ ] 6.2 Run axe on volunteer and NGO registration (nested contact fields) and sign-in pages; verify every input has a label and no serious/critical violations
- [ ] 6.3 Manual pass of sign-in, register, confirm, reset password, unlock for both scopes in letter_opener; verify every Devise flow completes

## 7. Email

- [ ] 7.1 Rewrite `email.css` with the design palette and font fallback stack, rebuild `layouts/mailer.html.erb` and the 9 app mailer templates plus Devise mailer templates for both scopes; verify mailer specs assert multipart with inline `style=` attributes and a text part containing the link
- [ ] 7.2 Render every mailer in letter_opener and one real client (Apple Mail or Gmail web); verify logo, colours and buttons render

## 8. Audits and release

- [ ] 8.1 Add CSP initializer in report-only mode with nonce for `script-src`, nonce all inline scripts; verify system spec run reports no CSP violations in the console for first-party code
- [ ] 8.2 Third-party request audit on event show and NGO form via system spec recording request origins; verify only app host, `cdn1.legalweb.io`, `*.tile.openstreetmap.org`, `data.wien.gv.at`
- [ ] 8.3 Keyboard-only walkthrough of events index per public-ui spec; verify focus order recorded in `docs/redesign/qa.md`
- [ ] 8.4 Rewrite README frontend section (Tailwind, importmap, no Node, `bin/dev`); verify `bin/dev` starts server and Tailwind watcher as documented
- [ ] 8.5 Full manual QA checklist (reuse `upgrade-ruby-rails-8` design D12) on staging against the design; verify results recorded in `docs/redesign/qa.md` and CI green

## Workflow follow-up

- Archive the change after production deploy and one week without UI regressions reported.
