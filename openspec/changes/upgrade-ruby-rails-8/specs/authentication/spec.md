# Spec Delta

## Purpose

Covers how volunteers (users) and organisations (NGOs) sign in, and which authentication guarantees must hold across framework upgrades.

## ADDED Requirements

### Requirement: Existing credentials remain valid
A volunteer or NGO account created before the upgrade SHALL be able to sign in with its unchanged email and password after the upgrade.

#### Scenario: Volunteer signs in with pre-upgrade password
- **WHEN** a user whose `encrypted_password` was written by the previous release submits the correct password on the sign-in form
- **THEN** the sign-in succeeds and the user lands on the events index

#### Scenario: NGO signs in with pre-upgrade password
- **WHEN** an NGO whose `encrypted_password` was written by the previous release submits the correct password on the NGO sign-in form
- **THEN** the sign-in succeeds and the NGO lands on its events index

### Requirement: One-time session reset at deploy
Sessions issued by the previous release SHALL be treated as signed out after the upgrade is deployed; no error is shown and the visitor is asked to sign in again.

#### Scenario: Pre-upgrade session cookie presented
- **WHEN** a browser sends a session cookie signed by the previous release to an authenticated page
- **THEN** the response redirects to the matching sign-in page without raising an error

### Requirement: Separate volunteer and NGO sign-in scopes
Volunteers and NGOs SHALL continue to authenticate through separate scopes with separate sign-in, registration, confirmation and password-reset pages, and a session for one scope SHALL NOT grant access to the other scope's pages.

#### Scenario: NGO session on volunteer page
- **WHEN** a signed-in NGO requests a page that requires a volunteer session
- **THEN** the request is redirected to the volunteer sign-in page

#### Scenario: NGO requires admin confirmation
- **WHEN** an NGO has confirmed its email but has not been confirmed by an administrator
- **THEN** sign-in is refused with the existing "awaiting admin confirmation" message

### Requirement: Volunteer account locking
Administrators SHALL be able to lock and unlock volunteer accounts from the admin interface, and a locked volunteer SHALL NOT be able to sign in, unchanged from current behaviour. Devise runs with `lock_strategy = :none` and `unlock_strategy = :none`: there is no automatic lock after failed attempts and no self-service unlock page.

#### Scenario: Admin locks a volunteer
- **WHEN** an administrator locks a volunteer account and that volunteer submits correct credentials
- **THEN** sign-in is refused with Devise's locked-account message

### Requirement: No third-party sign-in
The application SHALL NOT expose OmniAuth callback routes for any scope.

#### Scenario: OmniAuth route requested
- **WHEN** a request is made to `/users/auth/:provider/callback` or `/ngos/auth/:provider/callback`
- **THEN** the application responds with 404
