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
Volunteers and NGOs SHALL continue to authenticate through separate scopes with separate sign-in, registration, confirmation, password-reset and unlock pages, and a session for one scope SHALL NOT grant access to the other scope's pages.

#### Scenario: NGO session on volunteer page
- **WHEN** a signed-in NGO requests a page that requires a volunteer session
- **THEN** the request is redirected to the volunteer sign-in page

#### Scenario: NGO requires admin confirmation
- **WHEN** an NGO has confirmed its email but has not been confirmed by an administrator
- **THEN** sign-in is refused with the existing "awaiting admin confirmation" message

### Requirement: Volunteer account locking
Volunteer accounts SHALL lock after the configured number of failed attempts and unlock via the emailed unlock link, unchanged from current behaviour.

#### Scenario: Lock after failed attempts
- **WHEN** a volunteer exceeds the configured maximum of failed sign-in attempts
- **THEN** the account is locked and an unlock email is sent

### Requirement: No third-party sign-in
The application SHALL NOT expose OmniAuth callback routes for any scope.

#### Scenario: OmniAuth route requested
- **WHEN** a request is made to `/users/auth/:provider/callback` or `/ngos/auth/:provider/callback`
- **THEN** the application responds with 404
