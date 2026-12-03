# sqlc Discovery Checklist

## 1. Confirm sqlc is used

```bash
grep -l sqlc go.mod Makefile README.md 2>/dev/null
ls sqlc.yaml sqlc.yml 2>/dev/null
```

If GORM/sqlx only — this skill does not apply.

## 2. Read sqlc.yaml

Note:
- `schema` path(s) — often a **sibling migration app** (`../migration/...`); legacy repos use `db/migrations/` next to queries
- List every `sqlc.yaml` in the monorepo if multiple HTTP modules share one DB
- `queries` path
- `out` — generated package location
- `sql_package` — `pgx/v5` vs `database/sql`
- `emit_interface`, type overrides

## 3. Find regenerate command

```bash
grep -i sqlc Makefile README.md run.sh 2>/dev/null
```

Pin version if repo documents one.

## 4. Inspect existing queries

- File naming convention (`users.sql`, `proxy_exchanges.sql`)
- Query name pattern (`ListX`, `GetX`, `CreateX`)
- Pagination style (LIMIT/OFFSET vs keyset)
- Optional filter pattern (`sqlc.narg`)

## 5. Find pool wiring

```bash
grep -r "NewPool\|pgxpool" internal/ cmd/
```

How is `*pgxpool.Pool` passed to services?

## 6. Check type mapping

- Nullable columns → `pgtype.Text`, `pgtype.Int4`
- JSONB → `[]byte` or custom
- Money → decimal override in sqlc.yaml?

## 7. After changes

```bash
<discovered sqlc command>
go build ./...
```
