# Login Flow

Project-agnostic reference. Discover exact paths and response types from the target repo.

## Request

```json
{
  "email": "jane@example.com",
  "password": "secure-password"
}
```

Email normalized: `strings.ToLower(strings.TrimSpace(email))`.

## Validation sequence

| Step | Failure | HTTP |
|------|---------|------|
| Invite gate | not invited | 403 |
| User not found | — | 401 generic |
| No password hash | OAuth-only account | 401 `"uses Google sign-in"` |
| Wrong password | bcrypt fail | 401 generic |
| Inactive user | `active=false` | 403 `"not activated"` |
| Success | — | 200 + JWT |

**Always use generic message** for credential failures: `"invalid email or password"`.

## Issue session (typical)

Discover framework (chi/net/http JSON helper, Echo, Gin). Core steps:

1. `issuer.Issue(userID, email, name, …)` → `access_token`, expiry.
2. Optional HttpOnly cookie (discover cookie name).
3. JSON `LoginResponse` with `access_token`, `token_type`, `expires_in`.

```go
// chi / net/http style — discover httputil helpers
func (h *AuthHandler) respondLogin(w http.ResponseWriter, result LoginResult) {
    httputil.WriteJSON(w, http.StatusOK, dto.LoginResponse{
        AccessToken: result.AccessToken,
        TokenType:   result.TokenType,
        ExpiresIn:   result.ExpiresIn,
    })
}
```

## Token resolution (middleware + /me)

Typical order in `UserIDFromJWTRequest`:

1. `Authorization: Bearer <jwt>`
2. Cookie `om_session` (or discovered name)
3. Optional: legacy session format fallback

## Logout

`POST /api/auth/logout` (JWT required):

```go
c.SetCookie(&http.Cookie{
    Name:   "om_session",
    Value:  "",
    MaxAge: -1,
    Path:   "/",
})
return c.NoContent(http.StatusNoContent)
```

## Me

`GET /api/auth/me` (JWT required):

```json
{
  "id": 42,
  "email": "jane@example.com",
  "name": "Jane Doe",
  "auth_provider": "password",
  "active": true
}
```

No auth → `401 { "message": "not authenticated" }`.

## Google GIS sign-in (alternative login)

`POST /api/auth/google/credential`:

```json
{ "credential": "<google-id-token>" }
```

Flow:
1. Feature enabled when client ID configured; else 503
2. Validate credential with Google `idtoken.Validate`
3. Require verified email
4. Same invite gate as password login
5. Resolve or create user; link existing email accounts
6. `issueAuthSession` — same as password login

## Middleware whitelist

Ensure login path is in public routes — otherwise middleware blocks before handler:

```go
{Method: "POST", Path: "/api/auth/login"},
{Method: "POST", Path: "/api/auth/google/credential"},
```

## CORS note

When using cookies cross-origin: `AllowCredentials: true` + explicit origins (not `*`).

## Tests to add

- Valid login returns token + sets cookie
- Wrong password → 401 generic
- Inactive user → 403
- Invite gate on login
- /me with and without token
- Logout clears cookie
