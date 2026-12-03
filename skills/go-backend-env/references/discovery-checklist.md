# Env & Config Discovery Checklist

Run before adding or changing configuration in any Go backend.

## 1. Locate config package

```bash
# common locations
internal/config/
pkg/config/
config/
```

Read all `*.go` files — note separate loaders (app, postgres, logging).

## 2. Read env contract

- `.env.example` or `.env.sample` — source of truth for variable names
- `README.md` — deployment notes
- `docker-compose.yml` — injected env in containers

## 3. Identify database env style

| Style | Signs | Migrate resolution |
|-------|-------|-------------------|
| Component vars | `POSTGRES_*`, `DB_HOST` + `DB_USER` | `LoadPostgres()` or custom |
| Single URL | `DATABASE_URL` only | direct `os.Getenv` |
| Both | component vars preferred | check migrate CLI for precedence |

## 4. Find dev entrypoint

```bash
ls run.sh dev.sh Makefile justfile
grep -l "migrate" run.sh Makefile 2>/dev/null
```

Note: does it run migrate before server? swagger/sqlc generate?

## 5. Trace bootstrap in main

From `main.go` or `cmd/*/main.go`:

1. Which `Load*` functions are called?
2. In what order?
3. What fails fast vs logs-and-continues?
4. How is the pool created and passed to routes?

## 6. Check tests

`config_test.go` — existing validation patterns, `t.Setenv` usage.

## 7. Document changes

Always update `.env.example` when adding a variable. Match existing comment style.
