# Add Endpoint Checklist

## 1. Schema (if needed)

- [ ] Migration `.up.sql` + `.down.sql` in the **migration module** (not under HTTP `db/migrations/` on greenfield)
- [ ] Migrate up (migration app Task/script)
- [ ] `sqlc generate` in every HTTP module that shares the schema

## 2. Query layer

- [ ] SQL in repo's query directory
- [ ] Named by intent
- [ ] Indexes for filters

## 3. Service

- [ ] `NewService(...)` or repository method
- [ ] `context.Context` first param
- [ ] Auth checks before data access
- [ ] Sentinel errors
- [ ] `fmt.Errorf("op: %w", err)` wrapping

## 4. DTO

- [ ] Response struct with `json` tags
- [ ] `FromX()` mapper
- [ ] Pagination wrapper if list

## 5. Handler

- [ ] Constructor `NewXHandler(svc)`
- [ ] API annotations (if repo uses them)
- [ ] Auth at top
- [ ] Query parsing in `*_query.go` if >3 params
- [ ] Repo's error helper for 4xx/5xx
- [ ] `errors.Is` for sentinel mapping

## 6. Routes

- [ ] Service + handler constructed in setup
- [ ] Correct route group and auth middleware
- [ ] Path params match parsers

## 7. Docs & tests

- [ ] Regenerate OpenAPI if applicable
- [ ] Service test
- [ ] Query parser test if non-trivial

## 8. Frontend (if applicable)

- [ ] API module in feature `api/`
- [ ] Hook + loading/error/empty states

## Dev verify

```bash
./run.sh    # or discovered dev command
curl http://localhost:<port>/<new-endpoint>
```
