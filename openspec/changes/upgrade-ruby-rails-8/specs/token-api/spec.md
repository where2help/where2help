# Spec Delta

## Purpose

Records that the token-authenticated JSON API formerly served under `/api/v1` is removed and defines what any remaining caller receives.

## ADDED Requirements

### Requirement: Token API not served
The application SHALL NOT route any path under `/api/v1`, and SHALL NOT store per-user API tokens. Reason: the API existed for a mobile client that no longer exists; removing it shrinks the attack surface and the upgrade scope. Migration: none; no known callers.

#### Scenario: API path requested
- **WHEN** any request is made to a path under `/api/v1/` with or without an `Authorization: Token` header
- **THEN** the application responds with 404 and sets no `TOKEN` response header

#### Scenario: Token columns removed
- **WHEN** the database schema is loaded
- **THEN** the `users` table has no `api_token` or `api_token_valid_until` column and no index on `api_token`
