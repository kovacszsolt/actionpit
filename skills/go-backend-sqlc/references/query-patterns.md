# sqlc Query Patterns

Project-agnostic SQL conventions. Mirror existing query files in the target repo.

## File organization

One file per domain/table cluster:

```
db/queries/users.sql
db/queries/organizations.sql
db/queries/<entity>.sql
```

## Naming

```sql
-- name: <Verb><Entity><Qualifier> :<one|many|exec|copyfrom>
-- name: ListItemsPaginated :many
-- name: GetMembershipForUser :one
-- name: InsertItem :exec
-- name: DeleteItemsByProject :one
```

## Pagination

```sql
-- name: CountItemsByOrg :one
SELECT count(*)::bigint FROM items WHERE organization_id = $1;

-- name: ListItemsByOrgPaginated :many
SELECT id, name, created_at
FROM items
WHERE organization_id = $1
ORDER BY created_at DESC
LIMIT $2 OFFSET $3;
```

Cap `limit` in handler query parsing. Prefer keyset pagination for very large tables.

## Optional filters

```sql
AND (sqlc.narg('status')::text IS NULL OR status = sqlc.narg('status')::text)
```

## Analytics

Dedicated query files for dashboards:

```sql
-- name: GetUsageByDay :many
SELECT date_trunc('day', created_at) AS day, count(*)::bigint AS count
FROM events
WHERE org_id = $1 AND created_at >= $2 AND created_at < $3
GROUP BY 1 ORDER BY 1;
```

Return chart-ready rows — no client-side aggregation.

## Subquery for soft FK

When optional FK must not fail insert:

```sql
(SELECT t.id FROM related_table t WHERE t.id = sqlc.narg('fk_id')::int)
```

## Type mapping (pgx defaults)

| SQL | Go |
|-----|-----|
| INT / SERIAL | int32 |
| BIGINT | int64 |
| TIMESTAMPTZ | pgtype.Timestamptz |
| nullable TEXT | pgtype.Text |
| JSONB | []byte (or override) |

Check `sqlc.yaml` overrides for UUID, numeric/money, enums.
