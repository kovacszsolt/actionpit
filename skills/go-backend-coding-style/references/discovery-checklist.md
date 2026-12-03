# Coding Style Discovery Checklist

## 1. Pick reference files

Find the closest existing feature to what you're building:

```bash
ls internal/http/handlers/
ls internal/services/
```

Read handler + service + test together.

## 2. Note conventions

| Aspect | What to copy |
|--------|--------------|
| Error JSON | `{"message": "..."}` vs `{"error": "code"}` |
| 401 body | exact string |
| Error helper | `httplog.BadRequest`, `writeError`, etc. |
| Auth | `UserIDFromContext`, `c.Get("user")` |
| Pagination defaults | page=1, limit=20, max=100 |
| Import order | stdlib → third → internal |
| Module path | from `go.mod` |

## 3. Test patterns

```bash
grep -l "testPool\|SetupTest" internal/**/*_test.go
```

Copy skip conditions, cleanup helpers, `t.Helper()` usage.

## 4. DTO location

Single `responses.go` vs per-domain files — match repo.

## 5. Operation strings for logging

Discover naming: `"list_items"` vs `"ListItems"` — match existing handlers.

## 6. Sibling skills

| Need | Skill |
|------|-------|
| Env / run.sh | `go-backend-env` |
| sqlc | `go-backend-sqlc` |
| Migrations | `go-backend-migrations` |
| Layers / new endpoint | `go-backend-architecture` |
