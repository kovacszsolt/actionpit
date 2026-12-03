# Google sign-in — backend flow

## Request

- `POST` public JSON body: `{ "credential": "<Google ID token JWT>" }`
- Content-Type: `application/json`

## Validation

1. Trim credential; reject empty → sentinel `ErrGoogleCredentialRequired` → 400.
2. If `GOOGLE_OAUTH_CLIENT_ID` unset → disabled → 503 or 401 (discover handler mapping).
3. `idtoken.Validate(ctx, credential, clientID)` — audience must be the **Web** client ID.
4. Extract `sub`, `email`, `name`; require non-empty verified email (discover `email_verified` check).

## User resolution (typical order)

1. **By `google_sub`** — if found and `status` active → issue JWT.
2. **By email** — if exists:
   - Same `google_sub` or empty sub → link sub, issue JWT.
   - Different sub → conflict error.
3. **Create** — if `REGISTRATION_ENABLED` (or repo equivalent):
   - Insert user with `auth_provider=google`, active status per schema.
4. If registration disabled and no user → 403.

Reject **inactive** users where schema uses `status=inactive` or `active=false`.

## Response

Same login DTO as password auth:

```json
{
  "access_token": "...",
  "token_type": "Bearer",
  "expires_in": 604800
}
```

Issue via existing JWT issuer (`SESSION_SECRET`, TTL env).

## Handler responsibilities

- Bind JSON; call service with `r.Context()`.
- `errors.Is` for sentinels; generic 401 for invalid token.
- No business logic in handler.

## Testing

Override token parse in tests:

```go
var parseGoogleCredential = googleoauth.ParseCredential
// in test: parseGoogleCredential = func(...) (*Profile, error) { ... }
```

Table-test: disabled, empty credential, inactive user, registration disabled, happy paths.

## Not in scope

Server-side OAuth redirect, refresh tokens from Google, storing Google refresh tokens unless repo already does.