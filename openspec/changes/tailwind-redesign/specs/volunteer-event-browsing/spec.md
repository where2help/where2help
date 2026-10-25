# Spec Delta

## Purpose

Covers how volunteers browse events, filter them, page through long lists, view the event location and see their own schedule, independent of the JavaScript implementation.

## ADDED Requirements

### Requirement: Event filter
The events index SHALL offer a filter control (all / available / opted-in as today) that reloads the list with the chosen filter in the query string, so the filtered view is linkable.

#### Scenario: Choose filter
- **WHEN** a volunteer selects the "available" filter
- **THEN** the browser navigates to `/events?filter=available` and the list shows only events with available shifts

### Requirement: Load more without full reload
Event, ongoing event, shift schedule and personal schedule lists SHALL load the next page in place when the volunteer activates "load more", appending items grouped by date and replacing the control with the next-page control or removing it on the last page.

#### Scenario: Append next page
- **WHEN** a volunteer on the events index activates "load more"
- **THEN** the next page of events is appended under the correct date headings without the page scrolling to top, and the URL is unchanged

#### Scenario: Last page
- **WHEN** the appended page is the last one
- **THEN** the "load more" control is removed

#### Scenario: JavaScript unavailable
- **WHEN** scripting is disabled
- **THEN** "load more" is a plain link to the next page that renders a full HTML page

### Requirement: Event location map
The event detail page SHALL show a map centred on the event coordinates with a marker, using OpenStreetMap tiles, and SHALL not capture scroll-wheel or drag until the pointer is over the map.

#### Scenario: Map renders
- **WHEN** a volunteer opens an event with coordinates
- **THEN** a map at zoom 15 centred on those coordinates with one marker is visible and page scrolling over the map does not zoom it

#### Scenario: No coordinates
- **WHEN** an event has no coordinates
- **THEN** no map container is rendered and the textual address is shown

### Requirement: Shift opt-in and opt-out
From a shift page a signed-in volunteer SHALL be able to opt in or out with a single confirmation step and see the updated participation state and progress indicator immediately after.

#### Scenario: Opt in
- **WHEN** a signed-in volunteer confirms opt-in on a shift with free places
- **THEN** a participation is created, the shift page shows "opted in", the progress indicator increments, and a calendar download link is offered

### Requirement: Personal schedule
The schedule page SHALL list the volunteer's upcoming shifts and ongoing events grouped by date, newest page loadable in place, each with a link to the item and to its calendar download.

#### Scenario: Schedule with mixed items
- **WHEN** a volunteer with two upcoming shifts and one ongoing event opens the schedule
- **THEN** all three appear under their dates, in chronological order, each with a calendar link

### Requirement: Home page anchors
Links on the home page pointing to in-page sections SHALL scroll smoothly to the section and SHALL work as ordinary anchors without scripting.

#### Scenario: Anchor click
- **WHEN** a visitor clicks "help now" in the home navigation
- **THEN** the page scrolls to the corresponding section and the URL fragment updates
