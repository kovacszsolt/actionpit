# Migration Conventions

Mirror the target repo's existing migrations.

## Create table

**up:**

```sql
CREATE TABLE items (
    id SERIAL PRIMARY KEY,
    organization_id INT NOT NULL REFERENCES organizations (id) ON DELETE CASCADE,
    name VARCHAR(255) NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_items_organization_id ON items (organization_id);
```

**down:**

```sql
DROP TABLE IF EXISTS items;
```

## Add column + index

**up:**

```sql
ALTER TABLE events ADD COLUMN group_name VARCHAR(255);
CREATE INDEX events_group_name_idx ON events (group_name);
```

**down:**

```sql
DROP INDEX IF EXISTS events_group_name_idx;
ALTER TABLE events DROP COLUMN IF EXISTS group_name;
```

## Composite index

Match filter order in list queries:

```sql
CREATE INDEX events_org_project_idx ON events (organization_id, project_id);
```

## Data backfill (when safe)

```sql
INSERT INTO defaults (org_id, name)
SELECT o.id, 'default'
FROM organizations o
WHERE NOT EXISTS (SELECT 1 FROM defaults d WHERE d.org_id = o.id);
```

Document irreversible transforms. Down migration handles what can be reversed.

## Dirty state recovery

1. `./migrate.sh status` — note version + `dirty: true`
2. Fix SQL error / repair partial apply manually
3. `./migrate.sh force <version>`
4. `./migrate.sh up`

## Dev workflow

```bash
cp .env.example .env
./run.sh          # migrate up + server (if repo provides run.sh)
# or
./migrate.sh up && go run main.go
```
