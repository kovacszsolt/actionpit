# Google sign-in — environment contract

## Paired client IDs

| Side | Variable | Notes |
|------|----------|-------|
| Backend | `GOOGLE_OAUTH_CLIENT_ID` | Web application client ID from Google Cloud |
| Frontend | `VITE_GOOGLE_CLIENT_ID` | **Same value** as backend |

Mismatch causes `idtoken.Validate` failures.

## Related backend auth env (discover `.env.example`)

| Variable | Purpose |
|----------|---------|
| `SESSION_SECRET` | JWT signing |
| `JWT_TTL` / issuer / audience | Token lifetime and claims |
| `REGISTRATION_ENABLED` | Allow new users on first Google login |
| `CORS_ALLOWED_ORIGINS` | Must include frontend dev URL (e.g. `http://localhost:5173`) |
| `FRONTEND_BASE_URL` | Optional email/links |

## Google Cloud Console

For each environment:

- **Authorized JavaScript origins** — frontend URL (no path).
- **Authorized redirect URIs** — only if using redirect flow (not required for GIS credential POST).

## Deployment

- Never commit real client secrets to git.
- Document both vars in `backend/.env.example` and `frontend/.env.example`.
- Container deploy: inject same client ID to API and static frontend build.

## Workspace example

See `apps/cloud/backend/.env.example` and `apps/cloud/frontend/.env.example` (`VITE_GOOGLE_CLIENT_ID`).