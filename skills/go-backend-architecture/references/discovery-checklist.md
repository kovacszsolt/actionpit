# Architecture Discovery Checklist

## 1. Stack

```bash
head go.mod
grep -E "echo|gin|chi|fiber" go.mod
grep sqlc go.mod
grep swag go.mod
```

## 2. Layout

```bash
find internal -type d -maxdepth 3 | head -30
ls cmd/
```

Does the repo use `repositories/` or services call sqlc directly?

## 3. Route wiring

Read the routes setup file — note:
- Constructor pattern for services/handlers
- Middleware on groups
- Path param names (`:orgId` vs `:id`)
- Public vs authenticated routes

## 4. Handler conventions

Pick one existing handler as template:
- Auth extraction
- Error response shape (`{"message": "..."}`)
- Pagination response (`items`, `page`, `limit`, `total`)
- Query parsing location

## 5. DTO conventions

- Where mappers live (`FromX()`)
- Timestamp formatting
- Nullable fields as pointers

## 6. Service conventions

- Pool vs repository injection
- Authorization helpers (`assertMember`, etc.)
- Shared packages across apps in monorepo?

## 7. Dev & deploy

```bash
ls run.sh .env.example
cat README.md | head -80
```

## 8. Sibling skills

| Task | Skill |
|------|-------|
| Env, .env, run.sh, DB connection | `go-backend-env` |
| Login, registration, JWT auth | `go-backend-auth` |
| sqlc queries | `go-backend-sqlc` |
| Migrations (separate module) | `go-backend-migrations` |
| Google GIS sign-in | `google-sign-in` |
| Code style | `go-backend-coding-style` |
| This workspace map | `references/this-repo-layout.md` |
