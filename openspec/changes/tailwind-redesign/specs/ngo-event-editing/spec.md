# Spec Delta

## Purpose

Covers the interactive behaviours of the NGO event form: managing several shifts in one form, defaulting a new shift from the previous one, and resolving a Vienna address to coordinates.

## ADDED Requirements

### Requirement: Nested shift fields
The NGO event form SHALL allow adding and removing shift rows without a page reload, and SHALL submit all remaining rows together with the event. Removing a persisted shift SHALL mark it for destruction rather than deleting it immediately.

#### Scenario: Add shift
- **WHEN** an NGO clicks "add shift" on the event form
- **THEN** a new shift row with volunteers-needed, start and end fields appears below the existing rows and is included in the submitted parameters

#### Scenario: Remove unsaved shift
- **WHEN** an NGO removes a shift row that has not been saved
- **THEN** the row disappears and nothing about it is submitted

#### Scenario: Remove persisted shift
- **WHEN** an NGO removes a shift row that already exists in the database and saves the form
- **THEN** that shift is destroyed on save and volunteers who had opted in receive the existing "shift destroyed" email

### Requirement: New shift defaults from previous shift
A newly added shift row SHALL be pre-filled from the last existing row: same volunteers-needed and date, start time equal to the previous end time, end time equal to previous end plus the previous duration, rolling over to the next day when the end time passes midnight.

#### Scenario: Consecutive shift
- **WHEN** the last shift is 2026-05-01 09:00 to 12:00 with 5 volunteers and the NGO adds a shift
- **THEN** the new row shows 2026-05-01 12:00 to 15:00 with 5 volunteers

#### Scenario: Midnight rollover
- **WHEN** the last shift is 2026-05-01 20:00 to 23:00 and the NGO adds a shift
- **THEN** the new row shows start 2026-05-01 23:00 and end 2026-05-02 02:00

### Requirement: Address autocomplete
As the NGO types into the address field, the form SHALL suggest matching Vienna addresses from the Wien OGD address service and, on selection, SHALL fill hidden longitude and latitude fields and a human-readable approximate address of the form "<district>. Bezirk, <municipality>".

#### Scenario: Select suggestion
- **WHEN** an NGO types "Stephansplatz" and selects "1010, Stephansplatz 1" from the suggestions
- **THEN** the address field contains "1010, Stephansplatz 1", the hidden longitude and latitude contain the selected feature's coordinates, and approximate address reads "1. Bezirk, Wien"

#### Scenario: Suggestions are keyboard accessible
- **WHEN** suggestions are shown
- **THEN** arrow keys move the highlighted suggestion, Enter selects it, Escape closes the list, and the list is announced via `role="listbox"` with `aria-activedescendant`

#### Scenario: Service unavailable
- **WHEN** the address service returns an error or times out
- **THEN** the address field keeps the typed text, no suggestions are shown, and the form can still be submitted with the typed address and empty coordinates

### Requirement: Postal code derivation
When a suggestion lacks a postal code the displayed address SHALL derive it from the district number (district 1 to 9 → 10d0, district 10 to 23 → 1dd0).

#### Scenario: Derived postal code
- **WHEN** a suggestion has district "7" and no postal code
- **THEN** the displayed value starts with "1070, "

### Requirement: Time inputs in quarter hours
Shift start and end time controls SHALL offer minutes in 15-minute steps and SHALL submit values the server accepts unchanged.

#### Scenario: Quarter-hour selection
- **WHEN** an NGO sets a shift start to 09:45
- **THEN** the saved shift `starts_at` is 09:45 in the Vienna time zone
