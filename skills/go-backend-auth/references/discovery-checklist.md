# Auth Discovery Checklist

Run before adding or changing login/registration.

## 1. Find auth entrypoints

```bash
grep -r "login\|register\|activate" internal/http/routes/ internal/http/handlers/
ls internal/http/handlers/auth.go internal/http/handlers/users.go 2>/dev/null
```

## 2. Map endpoints

Read routes file — note:
- Public vs JWT-protected paths
- Path prefixes (`/api/auth/` vs `/api/users/`)
- Middleware on which groups

## 3. JWT / session

```bash
grep -r "RequireValidJWT\|RequireSession\|Bearer" internal/http/middleware/
ls internal/services/idtoken/ packages/shared/auth/ 2>/dev/null
```

Discover:
- Cookie name (`om_session`, `session`, etc.)
- Token TTL
- Claims shape
- Public route whitelist location

## 4. Password hashing

```bash
grep -r "bcrypt" internal/
```

Confirm cost factor and where hash/compare happens.

## 5. Registration extras

| Feature | How to detect |
|---------|---------------|
| Invite-only | `invited_emails`, `IsInvited`, `invite_check.go` |
| reCAPTCHA | `recaptcha.Verify`, `RECAPTCHA_*` env |
| Email activation | `key`, `key_end_date`, `ActivateUser` query |
| SMTP optional | `email.IsConfigured()` or similar |

## 6. Social login

```bash
grep -r "google\|oauth\|credential" internal/
```

GIS credential POST vs redirect callback — check if `/callback` route exists.

## 7. User queries

```bash
ls db/queries/users.sql
grep -E "Register|Activate|Login|Reset" db/queries/users.sql
```

## 8. DTO / response shapes

Read existing `LoginResponse`, `RegisterResponse` — match field names and status codes.

## 9. Tests to extend

```bash
ls internal/http/handlers/*auth*test.go internal/http/middleware/jwt_test.go
```

## 10. Config

Read `.env.example` for `SESSION_SECRET`, `JWT_*`, `RECAPTCHA_*`, `GOOGLE_*`, SMTP vars.
