# Auth database schema

**Always discover** migrations in the target repo. Patterns below are common variants — not defaults.

## Pattern A — activation + organizations (many SaaS backends)

| Column | Type | Notes |
|--------|------|-------|
| `id` | serial or UUID | PK |
| `email` | unique, lowercase | |
| `password_hash` | text nullable | OAuth-only users |
| `active` | boolean | false until activation |
| `key` / `key_end_date` | activation | |
| `auth_provider`, `google_sub` | | |
| password reset columns | | optional |

Optional `invited_emails`, organizations created on activation — discover services.

Typical sqlc names: `RegisterUser`, `ActivateUser`, `GetUserLoginByEmail`, `GetUserByGoogleSub`, `LinkGoogleAccount`.

## Pattern B — minimal users + GIS (this workspace example)

Read `apps/cloud/migration/db/migrations/postgres/000001_users.up.sql`:

| Column | Notes |
|--------|-------|
| `id` | UUID |
| `email` | unique |
| `password` | bcrypt hash nullable |
| `status` | `inactive` \| `active` (not boolean `active`) |
| `google_sub` | partial unique index |
| `auth_provider` | `password` \| `google` |
| CHECK | at least one of `password` or `google_sub` |

No public register flow in the API; Google + optional password login. No `invited_emails` table.

Queries: discover `db/queries/users.sql` in the HTTP module.

## Rules

- New DDL → **migration module** (`go-backend-migrations`), not inline in handlers.
- Never edit applied migration files — add a new version.
- Google user linking → full flow in `google-sign-in` skill.