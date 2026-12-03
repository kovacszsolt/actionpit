---
name: google-sign-in
description: End-to-end Google Identity Services (GIS) sign-in — browser credential, backend idtoken validation, JWT session, React provider, and env pairing. Use when wiring Google login, debugging GIS credential POST, or extending auth for chi + React SPAs.
---

# Google Sign-In (GIS credential flow)

One skill for **backend + frontend**. Uses Google Identity Services **ID token** posted to your API — not OAuth authorization-code redirect (unless the repo already has a `/callback` route; discover separately).

## When to use

* Add or fix `POST /api/auth/google/credential` (discover exact path).
* Wire `@react-oauth/google` on the login page.
* Pair `GOOGLE_OAUTH_CLIENT_ID` with `VITE_GOOGLE_CLIENT_ID`.
* Handle `REGISTRATION_ENABLED`, email linking, inactive users.
* Place Google button in login layout (`astryx-ui-building` → `design-layout-handoff.md`).

## When not to use

* Password-only login, JWT middleware wholesale → `go-backend-auth`
* OAuth redirect/callback server flow (different pattern).
* API key / proxy auth.

## Read first

| File | Content |
|------|---------|
| `references/discovery-checklist.md` | Locate handlers, routes, env, frontend feature |
| `references/backend-flow.md` | Validate token, user resolution, JWT |
| `references/frontend-flow.md` | Provider, hook, session, guards |
| `references/env-contract.md` | Client IDs, CORS, base URLs |

**This workspace paths:** `go-backend-architecture/references/this-repo-layout.md`.

## End-to-end checklist

### Backend

- [ ] `GOOGLE_OAUTH_CLIENT_ID` loaded; fail or disable endpoint if empty
- [ ] Public route on JWT middleware whitelist
- [ ] Handler binds `{ "credential": "..." }` DTO
- [ ] Service: `idtoken.Validate` with Web client ID as audience
- [ ] Require verified email; normalize lowercase
- [ ] Lookup `google_sub` → email link → create user (if registration allowed)
- [ ] Issue same JWT shape as password login (`access_token`, `token_type`, `expires_in`)
- [ ] Map errors: 400 missing credential, 401 invalid token, 403 inactive / registration disabled
- [ ] Service tests with injectable parse function

### Frontend

- [ ] `VITE_GOOGLE_CLIENT_ID` matches backend Web client ID
- [ ] `GoogleOAuthProvider` wraps router (or app root)
- [ ] Login page identity region: credential callback → `useGoogleLogin`
- [ ] `api/` POST credential; store session; `AuthProvider` establishes `/me`
- [ ] `RequireAuth` on dashboard routes; loading + error states
- [ ] Never log credential string

### Ops

- [ ] CORS allows frontend origin on API
- [ ] Google Cloud console: authorized JavaScript origins for dev/prod

## Sibling skills

| Task | Skill |
|------|-------|
| Handler/routes | `go-backend-architecture` |
| Env | `go-backend-env` |
| Users schema | `go-backend-auth` + migrations |
| Login UI structure | `astryx-ui-building` |

## Validation

```bash
go test ./internal/services/auth/...
# manual: sign in from login page, call GET /api/me with Bearer token
```