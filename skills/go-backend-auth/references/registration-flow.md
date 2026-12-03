# Registration Flow

Project-agnostic reference. Discover exact endpoints and DTOs from the target repo.

## Request (typical)

```json
{
  "name": "Jane Doe",
  "email": "jane@example.com",
  "password": "secure-password",
  "recaptcha_token": "..."   // optional, when reCAPTCHA enabled
}
```

## Validation sequence

| Step | Failure | HTTP |
|------|---------|------|
| Bind JSON | invalid body | 400 |
| Email required | missing | 400 |
| Email format | invalid regex | 400 |
| Invite gate | not in allowlist | 403 |
| Password required | empty | 400 |
| reCAPTCHA | verify fail | 403 |
| User exists | — | 200 success, null key (anti-enumeration) |

## Persistence

Typical insert:

```sql
-- users: email, name, password_hash, active=false
-- key: random activation code (e.g. 8 chars A-Z0-9)
-- key_end_date: NOW() + interval '2 hours'
```

Use bcrypt before insert:

```go
hash, err := bcrypt.GenerateFromPassword([]byte(password), bcrypt.DefaultCost)
```

## Email (optional)

When SMTP configured:
- Send registration email with activation code + link
- Link pattern: `{APP_BASE_URL}/activate?email=...&expires=...`
- Email failure → 500 (discover repo behavior)

When SMTP not configured:
- Log skip; registration still succeeds
- May return key in JSON response for dev

## Response (typical)

```json
{
  "success": true,
  "message": "registration successful",
  "key": "ABC12XYZ",
  "key_end_date": "2026-01-01T14:00:00Z"
}
```

Existing user (anti-enumeration):

```json
{
  "success": true,
  "message": "user already exists",
  "key": null,
  "key_end_date": null
}
```

## Activation (follow-up endpoint)

`POST /api/users/activate` (discover path):

```json
{ "email": "jane@example.com", "key": "ABC12XYZ" }
```

Typical flow:
1. SQL `ActivateUser` — `active=true` where key valid and not expired
2. Transaction side effects: personal org, default project
3. Optional welcome email
4. Return activated user DTO

Invalid/expired key → `401` with clear message.

## Handler placement

- Registration in **UserHandler** (account lifecycle)
- Not in AuthHandler (session establishment)

## Tests to add

- Valid registration creates inactive user
- Duplicate email returns success without key
- Invite gate blocks unlisted email
- reCAPTCHA failure returns 403
- Activation with valid/invalid key
