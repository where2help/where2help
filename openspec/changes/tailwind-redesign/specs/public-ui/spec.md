# Spec Delta

## Purpose

Guarantees for layout, responsiveness, accessibility and consistency across every page outside the admin interface, independent of the specific visual design chosen.

## ADDED Requirements

### Requirement: Responsive layout
Every public page SHALL be usable without horizontal scrolling at viewport widths from 320px to 1920px, with navigation collapsing into a toggleable menu below the medium breakpoint.

#### Scenario: Phone width
- **WHEN** the events index is rendered at 375px wide
- **THEN** the page has no horizontal overflow, the primary navigation is behind a menu toggle, and each event row shows date, time, title, location and progress without truncation of the title

#### Scenario: Desktop width
- **WHEN** the events index is rendered at 1280px wide
- **THEN** the navigation is fully visible inline and content is constrained to a centred max-width container

### Requirement: Shared layout chrome
Every public page SHALL render the same header navigation, flash message area, footer and skip-to-content link, with navigation items depending on whether a volunteer, an NGO or nobody is signed in.

#### Scenario: Signed-out navigation
- **WHEN** a visitor who is not signed in loads the home page
- **THEN** the navigation shows links to events, volunteer sign-in/registration, NGO sign-in and the language switcher

#### Scenario: NGO navigation
- **WHEN** a signed-in NGO loads any page
- **THEN** the navigation shows its events, ongoing events, blocked users, profile and sign-out, and no volunteer links

### Requirement: Flash messages
Notices and alerts SHALL render in a dismissible, visually distinct region directly below the navigation, with role `status` for notices and `alert` for errors.

#### Scenario: Error flash
- **WHEN** a sign-in attempt fails
- **THEN** the page shows the Devise error message in an element with `role="alert"` that can be dismissed without reloading

### Requirement: Accessibility baseline
Public pages SHALL have a single `h1`, logical heading order, labelled form controls, keyboard-reachable interactive elements with visible focus, and text contrast of at least 4.5:1 against its background.

#### Scenario: Automated audit
- **WHEN** an axe-core audit runs against the home page, events index, event show, shift opt-in, volunteer registration and NGO event form
- **THEN** no violations of severity "serious" or "critical" are reported

#### Scenario: Keyboard-only navigation
- **WHEN** a user tabs through the events index without a mouse
- **THEN** the skip link, every navigation item, the filter control, every event row and the load-more control receive visible focus in reading order

### Requirement: Language switching
The language switcher SHALL offer German and English on every public page and SHALL preserve the current path when switching.

#### Scenario: Switch locale on event page
- **WHEN** a visitor on `/events/42` switches to English
- **THEN** they remain on the event page and all interface strings render in English

### Requirement: Progress indicator
Each event and shift row SHALL show how many volunteers are confirmed against how many are needed as both a visual bar and text, and SHALL indicate when the current volunteer is already signed up.

#### Scenario: Partially filled shift
- **WHEN** a shift needs 10 volunteers and 4 are confirmed
- **THEN** the row shows a bar at 40% and the text "4 / 10" (localised), and if the current volunteer is one of the 4 the row is marked as "opted in"

### Requirement: Branded email layout
Transactional emails SHALL use the same colour palette and logo as the site, with CSS inlined so they render in clients that strip `<style>` blocks, and SHALL include a plain-text alternative.

#### Scenario: Confirmation email
- **WHEN** a volunteer confirmation email is generated
- **THEN** it is multipart with an HTML part whose styles are inline attributes and a text part containing the confirmation link
