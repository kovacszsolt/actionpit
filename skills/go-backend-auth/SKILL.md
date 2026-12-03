---
name: go-backend-auth
description: Implements and extends user registration and login in Go HTTP backends — password auth, email activation, JWT/session cookies, invite gates, reCAPTCHA, Google sign-in, password reset. Use when adding auth endpoints, login/register flows, JWT middleware, or user account lifecycle features in any layered Go API.
---

# Go Backend — User Login & Registration

Project-agnostic patterns for password + JWT auth, account activation, and optional social login in Go HTTP backends.

## When to use

* Add or change registration, login, logout, or `/me` endpoints.
* Wire JWT middleware and public-route whitelist.
* Implement email activation or password reset.
* Add invite-only registration gate.
* Integrate reCAPTCHA (if present in repo).
* **Google Identity Services (GIS)** → use **`google-sign-in`** skill (backend + frontend).
* Review or debug auth flows.

## When not to use

* API-key / upload-token ingest auth (separate middleware pattern).
* OAuth redirect/callback server flow — discover if repo uses GIS credential POST instead.
* Frontend auth UI — see frontend skills/rules.

## Repository discovery (always first)

| What | Where to look |
|------|---------------|
| Auth handlers | `internal/http/handlers/auth.go`, `users.go` |
| Routes | `internal/http/routes/` — public vs protected groups |
| JWT middleware | `internal/http/middleware/jwt.go`, `auth.go` |
| Token issuer | `internal/services/idtoken/`, `packages/shared/auth/` |
| Session/cookie | `internal/services/session/` |
| Invite gate | `invite_check.go`, `internal/services/invite/` |
| Email | `internal/services/email/` |
| reCAPTCHA | `internal/services/recaptcha/` |
| Google sign-in | `internal/services/googleoauth/` |
| User SQL | `db/queries/users.sql` |
| Auth env | `SESSION_SECRET`, `JWT_*`, `RECAPTCHA_*`, `GOOGLE_*`, SMTP |
| Tests | `*_test.go` in handlers, middleware, services |

Read all `references/` files before implementing.

## Typical handler split

| Handler | Responsibility |
|---------|----------------|
| **AuthHandler** | Session establishment — login, logout, me, social sign-in |
| **UserHandler** | Account lifecycle — register, activate, forgot/reset password, profile lookup |

Mirror existing split in the target repo — do not merge unless the repo already does.

## Typical endpoints

Discover actual paths from `routes.go`. Common layout:

| Method | Path | Auth | Purpose |
|--------|------|------|---------|
| `POST` | `/api/users/register` | Public | Create inactive user + activation key |
| `POST` | `/api/users/activate` | Public | Activate with email + key |
| `POST` | `/api/auth/login` | Public | Password login → JWT |
| `POST` | `/api/auth/logout` | JWT | Clear session cookie |
| `GET` | `/api/auth/me` | JWT | Current user profile |
| `POST` | `/api/users/forgot-password` | Public | Send reset key |
| `POST` | `/api/users/reset-password` | Public | Set new password with key |
| `POST` | `/api/auth/google/credential` | Public | GIS credential → JWT (if enabled) |

## Middleware pattern

Protect the `/api` group with JWT middleware; whitelist public auth routes:

```go
var publicRoutes = []PublicRoute{
    {Method: "POST", Path: "/api/users/register"},
    {Method: "POST", Path: "/api/auth/login"},
    {Method: "POST", Path: "/api/users/activate"},
    // forgot-password, reset-password, google/credential ...
}
api.Use(RequireValidJWT(issuer, publicRoutes))
```

- `OPTIONS` requests bypass auth.
- On failure: `401 { "message": "not authenticated" }`.
- Set `userID` on context for downstream handlers.

Discover token resolution order: usually `Authorization: Bearer` first, then session cookie.

## Registration workflow

See `references/registration-flow.md`.

Summary:

1. Bind + validate request (email format, password required).
2. Optional: invite gate (`invited_emails` table).
3. Optional: reCAPTCHA v3 verify (action e.g. `"register"`).
4. If user exists → return success without revealing existence (anti-enumeration).
5. bcrypt hash password.
6. Insert user with `active=false`, activation key + expiry (e.g. 2h).
7. Send registration email if SMTP configured; succeed even if email skipped.
8. Return activation key in response (discover if repo exposes key in JSON).

## Login workflow

See `references/login-flow.md`.

Summary:

1. Normalize email (lowercase, trim).
2. Optional: invite gate.
3. Load user by email; generic `401` on missing/wrong password.
4. Reject OAuth-only accounts on password login.
5. Reject inactive users (`403`).
6. `bcrypt.CompareHashAndPassword`.
7. Issue JWT (HS256, configurable TTL e.g. 7 days).
8. Set HttpOnly session cookie + return `id_token` in JSON.

## Session / JWT pattern

Typical dual delivery:

- **Cookie:** `om_session` (or discover name) — `HttpOnly`, `SameSite=Lax`, `Path=/`
- **JSON:** `{ "id_token": "...", "token_type": "Bearer", "expires_in": ... }`

Claims usually include: `sub` (user ID), `email`, `name`, `email_verified`, `iss`, `aud`, `exp`.

Signing key from `SESSION_SECRET`. Issuer/audience from `JWT_ISSUER` / `JWT_AUDIENCE` or derived from `API_BASE_URL` / `APP_BASE_URL`.

Shared token package in monorepos: check `packages/shared/auth` for reuse across services.

## Activation workflow

1. `POST` with `{ email, key }`.
2. SQL: set `active=true` where key matches and not expired.
3. Side effects in transaction: personal organization, default project (discover from `organization.Service`).
4. Optional welcome email.

## Password reset workflow

1. **Forgot:** generic success message always (anti-enumeration); only act on active password users.
2. Generate reset key + expiry; store in user row.
3. Send email with reset link if SMTP configured.
4. **Reset:** validate key + expiry; bcrypt new password; clear reset key.

## Google sign-in

End-to-end GIS credential flow (validate ID token, JWT session, React provider, env pairing) lives in **`google-sign-in`**. This skill covers password/JWT/middleware only.

## Database (typical)

See `references/database-schema.md`.

Discover actual columns from migrations. See `references/database-schema.md` — Pattern A (activation/invite) vs Pattern B (minimal UUID users) are both valid; **do not assume** invite/organization tables exist.

## Env vars (typical)

See `references/env-vars.md`.

Minimum: `SESSION_SECRET`, `APP_BASE_URL` (email links).  
Optional: reCAPTCHA, Google client ID, SMTP.

## Security rules

* bcrypt for passwords (`golang.org/x/crypto/bcrypt`, default cost).
* Generic error messages on login (`"invalid email or password"`).
* Anti-enumeration on register and forgot-password.
* Never log passwords, JWTs, or activation keys.
* reCAPTCHA on register only (typical) — not on login.
* Fail fast if `SESSION_SECRET` missing in production.

## Adding a new auth feature

1. Discover existing handlers, middleware whitelist, DTO shapes.
2. Add migration if new user columns/tables needed.
3. Add sqlc queries in `users.sql` (or equivalent).
4. Implement in service or handler (match repo layering).
5. Register route on correct group; update public whitelist if unauthenticated.
6. Add Swaggo annotations if repo uses them.
7. Test: middleware whitelist, invite gate, happy path, error cases.

## Validation

```bash
go test ./internal/http/handlers/... ./internal/http/middleware/...
go test ./internal/services/invite/... ./internal/services/googleoauth/...
go build ./...
```

Manual smoke:

```bash
curl -X POST http://localhost:<port>/api/users/register -d '{"email":"...","password":"...","name":"..."}'
curl -X POST http://localhost:<port>/api/auth/login -d '{"email":"...","password":"..."}'
curl http://localhost:<port>/api/auth/me -H "Authorization: Bearer <token>"
```

## Sibling skills

| Task | Skill |
|------|-------|
| Env vars | `go-backend-env` |
| Migrations | `go-backend-migrations` |
| sqlc queries | `go-backend-sqlc` |
| Handler layering | `go-backend-architecture` |
| Google GIS (E2E) | `google-sign-in` |
| Code style | `go-backend-coding-style` |

**In this workspace:** `go-backend-architecture/references/this-repo-layout.md`.

## Examples

* "Add invite-only check to registration."
* "Wire Google GIS sign-in endpoint."
* "Add forgot-password flow with email."
* "Why does login return 403 for new user?"
