# Spec Delta

## MODIFIED Requirements

### Requirement: Separate volunteer and NGO sign-in scopes
Volunteers and NGOs SHALL continue to authenticate through separate scopes with separate sign-in, registration, confirmation, password-reset and unlock pages, and a session for one scope SHALL NOT grant access to the other scope's pages. Each of these pages SHALL meet the public-ui responsive and accessibility requirements and SHALL make clear which scope (volunteer or organisation) it belongs to.

#### Scenario: NGO session on volunteer page
- **WHEN** a signed-in NGO requests a page that requires a volunteer session
- **THEN** the request is redirected to the volunteer sign-in page

#### Scenario: NGO requires admin confirmation
- **WHEN** an NGO has confirmed its email but has not been confirmed by an administrator
- **THEN** sign-in is refused with the existing "awaiting admin confirmation" message

#### Scenario: Scope visible on sign-in pages
- **WHEN** a visitor opens `/users/sign_in` and `/ngos/sign_in`
- **THEN** each page's heading names the scope ("volunteer" or "organisation", localised) and links to the other scope's sign-in page

#### Scenario: Registration form accessible
- **WHEN** an axe-core audit runs on the volunteer and NGO registration forms including the nested contact fields
- **THEN** every input has an associated label and no serious or critical violations are reported
