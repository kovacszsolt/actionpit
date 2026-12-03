# Migration Discovery Checklist

## 1. Locate migrations

```bash
find . -name "*.up.sql" | head -5
ls db/migrations/ migrations/ migration/ 2>/dev/null
```

**First:** check for a **separate migration app** (`apps/*/migration/`, `cmd/migrate` with its own `go.mod`). If present, HTTP backends should not get new `db/migrations/` folders.

Note numbering scheme: `000001`, `20240101120000`, etc.

Greenfield default: `go-backend-migrations/references/greenfield-layout.md`.

## 2. Find migrate CLI

```bash
ls cmd/migrate/main.go
grep -r "golang-migrate" go.mod cmd/
```

Read `resolveDatabaseURL()` or equivalent — which env vars?

## 3. Find run wrappers

```bash
ls migrate.sh run.sh
grep migrate Makefile 2>/dev/null
```

Does `run.sh` call migrate before server start?

## 4. Check sqlc sync

```bash
grep schema sqlc.yaml
```

Migration folder must match sqlc `schema` path.

## 5. Next version number

```bash
ls db/migrations/*.up.sql | sort | tail -1
```

## 6. Down migration style

Read an existing `.down.sql` pair — match DROP order and `IF EXISTS` usage.

## 7. Post-migration

```bash
<migrate up>
<sqlc generate if used>
go test ./...
```
