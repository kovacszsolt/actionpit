# Google sign-in — frontend flow

## Bootstrap

1. Load `VITE_GOOGLE_CLIENT_ID` (Vite: `import.meta.env`).
2. Wrap routes with `GoogleOAuthProvider` from `@react-oauth/google` and `clientId={...}`.
3. If client ID missing, show config hint on login page — do not mount broken GIS.

## Login UI

Place GIS in the login page **identity** region (see `astryx-ui-building/references/design-layout-handoff.md`):

- Hero (title/subtitle) above divider.
- `GoogleLogin` or custom button that receives `credential` callback.

## Hook pattern

```text
credential string
  → POST /auth/google/credential via feature api/
  → save access_token + expires_in (localStorage/sessionStorage — discover session.ts)
  → establishSession() (GET /me, update AuthProvider)
  → navigate to dashboard
```

- Expose `isLoading`, `error`, `reset` for UI.
- Map `ApiError` to user-facing message; no credential in logs.

## Session + guards

- `AuthProvider`: `pending` | `authenticated` | `unauthenticated`.
- `RequireAuth`: redirect to login when unauthenticated.
- `LoginPage`: redirect away if already authenticated.

## API module

Thin wrapper on shared client:

```ts
apiRequest<LoginResponse>('/auth/google/credential', {
  method: 'POST',
  body: { credential },
});
```

Path may be prefixed with `/api` — discover client base URL.

## Layering

- Page composes layout + `GoogleCredentialButton` + error alert.
- No fetch inside presentational components.
- Types align with backend DTO (`LoginResponse`).

## Astryx

Prefer Astryx layout components for login shell; GIS button sits inside card stack. Colors from theme only.