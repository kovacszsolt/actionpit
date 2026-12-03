# Google sign-in — discovery

## Backend

```bash
grep -r "google/credential\|GoogleCredential" internal/http/
grep -r "LoginWithGoogleCredential\|ParseCredential" internal/services/
grep GOOGLE .env.example
```

| What | Typical location |
|------|------------------|
| Route | `internal/http/routes/routes.go` |
| Handler | `internal/http/handlers/auth.go` |
| DTO | `internal/http/dto/auth.go` — `GoogleCredentialRequest` |
| Validate | `internal/services/googleoauth/` or inline `idtoken.Validate` |
| Auth service | `internal/services/auth/service.go` |
| JWT issuer | `internal/services/jwt/` |
| Middleware whitelist | public `POST` for credential path |
| Users queries | `db/queries/users.sql` — `GetUserByGoogleSub`, `CreateGoogleUser`, `LinkGoogleUser` |
| Tests | `service_google_test.go` |

## Frontend

```bash
grep -r "GoogleOAuthProvider\|GoogleLogin" src/
grep VITE_GOOGLE .env.example
```

| What | Typical location |
|------|------------------|
| Env | `VITE_GOOGLE_CLIENT_ID` |
| Provider | `app/router.tsx` or `Providers.tsx` |
| API | `features/auth/api/googleCredential.ts` |
| Hook | `features/auth/hooks/useGoogleLogin.ts` |
| Button | `features/auth/components/GoogleCredentialButton.tsx` |
| Page | `features/auth/pages/LoginPage.tsx` |
| Session | `features/auth/session.ts`, `context/AuthProvider.tsx` |
| Guard | `features/auth/components/RequireAuth.tsx` |

## Workspace example

| Layer | Path |
|-------|------|
| Backend handler | `apps/cloud/backend/internal/http/handlers/auth.go` |
| Route | `POST /api/auth/google/credential` |
| Frontend API | `apps/cloud/frontend/src/features/auth/api/googleCredential.ts` |