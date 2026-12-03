# Auth Environment Variables

Discover exact names from target repo `.env.example`. Typical conventions:

## Required (production)

| Variable | Purpose |
|----------|---------|
| `SESSION_SECRET` | JWT / session signing key |

## URLs (defaults derived when empty)

| Variable | Typical default | Purpose |
|----------|-----------------|---------|
| `API_BASE_URL` | `http://localhost:{PORT}` | JWT issuer, Swagger |
| `APP_BASE_URL` | same as API or frontend URL | JWT audience, email links |
| `JWT_ISSUER` | `API_BASE_URL` | Token `iss` claim |
| `JWT_AUDIENCE` | `APP_BASE_URL` | Token `aud` claim |

## reCAPTCHA (register only, typical)

| Variable | Purpose |
|----------|---------|
| `RECAPTCHA_SITE_KEY` | Frontend widget |
| `RECAPTCHA_SECRET_KEY` | Server verify |
| `RECAPTCHA_MIN_SCORE` | v3 threshold (default 0.5) |

Enabled when both site + secret keys are set.

## Google sign-in (GIS)

| Variable | Purpose |
|----------|---------|
| `GOOGLE_OAUTH_CLIENT_ID` | Credential validation; enables feature when set |
| `GOOGLE_OAUTH_CLIENT_SECRET` | May be unused in GIS flow |
| `GOOGLE_OAUTH_REDIRECT_URL` | Only if redirect OAuth — check for callback route |

## SMTP (transactional email)

| Variable | Purpose |
|----------|---------|
| `SMTP_HOST`, `SMTP_PORT` | Server |
| `SMTP_USER`, `SMTP_PASSWORD` | Auth |
| `SMTP_FROM_NAME`, `SMTP_FROM_EMAIL` | From header |

Registration/activation/password-reset emails skipped when SMTP not configured.

## Legacy / optional

| Variable | Purpose |
|----------|---------|
| `ALLOWED_REDIRECT_HOSTS` | Post-login redirect allowlist |
| `LOGIN_TOKEN_QUERY_PARAM` | Token in URL for redirect flows (default `token`) |

## Feature flags (derived, typical)

```go
cfg.RecaptchaEnabled = siteKey != "" && secretKey != ""
cfg.GoogleOAuthEnabled = clientID != ""
```

No separate `*_ENABLED` env unless repo uses them.

## Security

- Never commit `SESSION_SECRET` or SMTP password.
- Rotate `SESSION_SECRET` invalidates all existing JWTs.
- Use strong random secret in production (32+ bytes).

## Wiring in main

```go
cfg := config.Load()
tokens, err := idtoken.NewIssuer(cfg.SessionSecret, cfg.JWTIssuer, cfg.JWTAudience)
// pass tokens to routes.SetupRoutes → RequireValidJWT(tokens, nil)
```

Discover constructor signature from repo.
