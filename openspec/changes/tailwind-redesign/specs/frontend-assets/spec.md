# Spec Delta

## Purpose

Defines how stylesheets, scripts, fonts and third-party browser resources are built, fingerprinted and delivered for the public site.

## ADDED Requirements

### Requirement: Build without Node
Production asset compilation SHALL complete with only Ruby and the gems in the lockfile installed; no Node.js, npm or yarn SHALL be required on the build or production host.

#### Scenario: Precompile on a host without Node
- **WHEN** `bin/rails assets:precompile` runs on a host where `node` is not on the PATH
- **THEN** it exits 0 and produces fingerprinted `tailwind-*.css` and `application-*.js` files under `public/assets`

### Requirement: Fingerprinted, cache-busting assets
Every stylesheet, script, font and image referenced by a page SHALL be served under a content-hashed path with far-future cache headers, and references SHALL update automatically when the content changes.

#### Scenario: Stylesheet changes
- **WHEN** a Tailwind class is added to a view and assets are rebuilt
- **THEN** the compiled stylesheet URL in the page changes and the old URL is no longer referenced

### Requirement: Scripts loaded as ES modules via import map
Application JavaScript SHALL be delivered as native ES modules declared in an import map; no bundler step SHALL be required.

#### Scenario: Module resolution
- **WHEN** the page loads in a current evergreen browser
- **THEN** `application.js`, Turbo, Stimulus and every Stimulus controller resolve through the import map with no console errors

### Requirement: Self-hosted fonts
The FSWSans font SHALL be served from the application's own asset host with `font-display: swap`; the Google Fonts request for Open Sans SHALL be removed.

#### Scenario: No third-party font request
- **WHEN** any public page loads
- **THEN** no request is made to `fonts.googleapis.com` or `fonts.gstatic.com` and body text renders in FSWSans

### Requirement: Permitted third-party browser resources
The only third-party origins a public page SHALL load resources from are the cookie consent provider (legalweb.io), OpenStreetMap tile servers and the Wien OGD address service; all other scripts and styles SHALL be first-party.

#### Scenario: Third-party audit
- **WHEN** an event show page with a map and the NGO event form are loaded
- **THEN** every network request origin is the application host, `cdn1.legalweb.io`, `*.tile.openstreetmap.org` or `data.wien.gv.at`

### Requirement: Content Security Policy compatible
Inline scripts SHALL carry the request nonce and all behaviour SHALL be attached via data attributes, so a nonce-based CSP can be enabled without breaking functionality.

#### Scenario: CSP report-only enabled
- **WHEN** the application runs with the Rails CSP initializer in report-only mode with a nonce for `script-src`
- **THEN** every page of the manual QA checklist works and the browser console reports no CSP violations from first-party code
