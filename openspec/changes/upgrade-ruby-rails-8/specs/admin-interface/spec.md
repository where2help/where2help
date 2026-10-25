# Spec Delta

## Purpose

Gives administrators a back office to manage volunteers, NGOs, events, ongoing events, categories, abilities and languages, and to read platform statistics.

## ADDED Requirements

### Requirement: Administrator-only access
Only a signed-in volunteer account flagged as administrator SHALL reach any page under `/admin`; everyone else is redirected to the volunteer sign-in page.

#### Scenario: Non-admin requests admin page
- **WHEN** a signed-in volunteer without the admin flag requests `/admin`
- **THEN** the response redirects to the volunteer sign-in page

#### Scenario: Admin requests dashboard
- **WHEN** a signed-in administrator requests `/admin`
- **THEN** the dashboard renders with status 200

### Requirement: Managed resources
The admin interface SHALL provide index, show, create, edit and delete pages for users, NGOs, events, ongoing events, ongoing event categories, abilities and languages, with filters and batch actions on the index pages.

#### Scenario: Resource index renders
- **WHEN** an administrator requests the index page of each managed resource
- **THEN** each page renders with status 200 and lists existing records

#### Scenario: Edit form saves
- **WHEN** an administrator submits a valid edit form for an NGO
- **THEN** the NGO is updated and the administrator is redirected to its show page

### Requirement: Soft-deleted records visible to admins
Admin index pages SHALL offer scopes to show active, deleted and all records for soft-deletable resources, and admin show pages SHALL open soft-deleted records.

#### Scenario: Deleted scope lists soft-deleted users
- **WHEN** an administrator selects the "deleted" scope on the users index
- **THEN** only users with a non-null `deleted_at` are listed

#### Scenario: Show soft-deleted record
- **WHEN** an administrator opens the show page of a soft-deleted event by id
- **THEN** the page renders with status 200 instead of 404

### Requirement: Destroy with dependent records reports error
Destroying a record whose dependents prevent deletion SHALL show the validation error on the admin page rather than a server error.

#### Scenario: Destroy blocked
- **WHEN** an administrator deletes a record whose destroy fails with errors
- **THEN** the administrator is redirected back with the error messages in the flash

### Requirement: Dashboard statistics
The dashboard SHALL show cumulative statistics (registrations, confirmed accounts, shifts, participations, volunteers needed vs. registered, hours needed vs. invested, ongoing event participation) and SHALL recompute the same statistics for a user-chosen date range without a full page reload.

#### Scenario: Cumulative statistics
- **WHEN** an administrator opens the dashboard
- **THEN** the "Statistik gesamt bisher" tab shows user, NGO, shift, participation, hours and ongoing event counts computed over all records including soft-deleted ones

#### Scenario: Date-filtered statistics
- **WHEN** an administrator submits a from and to date on the dashboard
- **THEN** the statistics fields update in place with values restricted to that range and a "report created at" timestamp

### Requirement: NGO admin confirmation
An administrator SHALL be able to confirm a pending NGO from the admin interface, which triggers the existing confirmation email to the NGO.

#### Scenario: Confirm NGO
- **WHEN** an administrator triggers the confirm action on an unconfirmed NGO
- **THEN** the NGO's admin-confirmed timestamp is set and the admin-confirmed email is enqueued
