# Spec Delta

## Purpose

Lets volunteers and NGOs download an iCalendar file for a single shift or a whole event so they can add it to their own calendar.

## ADDED Requirements

### Requirement: Shift calendar download
A signed-in volunteer SHALL be able to download an `.ics` file for a shift containing one VEVENT with the event title, description, address, start and end time, a link back to the shift page, the volunteer's email as attendee, and an alarm.

#### Scenario: Download shift calendar
- **WHEN** a signed-in volunteer requests `GET /shifts/:id/cal`
- **THEN** the response has content type `text/calendar`, parses as a valid VCALENDAR with exactly one VEVENT, and that VEVENT has SUMMARY equal to the event title, DTSTART and DTEND equal to the shift times, LOCATION equal to the event address, URL pointing at the shift page, an ATTENDEE with the volunteer's email and one VALARM

### Requirement: Event calendar download
A signed-in NGO SHALL be able to download an `.ics` file for one of its events with the same fields as a shift download, using the event's own start and end time and the NGO's email as attendee.

#### Scenario: Download event calendar
- **WHEN** a signed-in NGO requests `GET /ngos/events/:id/cal` for an event it owns
- **THEN** the response has content type `text/calendar` and the single VEVENT carries the event title, description, address, start and end time, event URL, NGO email attendee and one VALARM

### Requirement: Unsupported item rejected
Calendar generation SHALL reject any item that is neither a shift nor an event.

#### Scenario: Invalid item type
- **WHEN** calendar generation is invoked with an ongoing event or any other record
- **THEN** it raises an argument error and no calendar is produced
