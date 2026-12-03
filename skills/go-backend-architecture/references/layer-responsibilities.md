# Layer Responsibilities

Adapt to the target repo — some projects omit `repositories/` or use shared packages.

## cmd / main

- Entrypoint, config, pool, middleware, route setup
- Graceful shutdown
- No business logic

## config

- Typed env loaders
- Fail-fast validation for required vars
- No business logic

## routes

- Dependency injection hub
- Construct services and handlers once
- Register routes on framework groups
- No request handling

## handlers

- Request binding (path, query, body)
- Auth context extraction
- Call services
- Map domain errors → HTTP status
- Map results → DTOs
- API doc annotations (if swaggo/utoipa)

**Forbidden:** SQL, business rules, direct pool usage (unless legacy code being refactored).

## handlers/*_query.go

- Pure param parsing
- Typed structs + sentinel errors
- Table-driven tests

## dto

- HTTP request/response shapes
- `FromX()` mappers from service/domain types
- Formatting helpers (timestamps, money)

## middleware

- Auth (JWT, session, API key, upload token)
- Context helpers (`UserIDFromContext`)
- Discover from existing middleware package

## services

- Business logic and orchestration
- Authorization before mutations
- Calls db layer (sqlc or repository)
- Sentinel domain errors
- Unit/integration tests

## repositories (when present)

- Persistence adapters over sqlc
- No HTTP knowledge

## db (sqlc generated)

- Generated queries + pool constructor
- Do not hand-edit `*.sql.go`

## eventlog / logging wrapper

- Structured event publish
- HTTP error middleware integration
- Discover if repo uses sbeventlog, slog, OpenObserve, etc.
