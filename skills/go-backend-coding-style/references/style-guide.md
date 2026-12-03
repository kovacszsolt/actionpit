# Style Guide

Discover specifics from the target repo. Patterns below are common defaults.

## File placement

| Concern | Typical location |
|---------|------------------|
| HTTP handler | `internal/http/handlers/<domain>.go` |
| Query parsing | `internal/http/handlers/<domain>_query.go` |
| Response types | `internal/http/dto/` |
| Business logic | `internal/services/<domain>/service.go` |
| Config | `internal/config/` |

## Handler error responses

**401:**

```go
return c.JSON(http.StatusUnauthorized, map[string]string{"message": "not authenticated"})
```

**400** (with logging enrichment when repo supports it):

```go
return badRequest(c, "list_items", err, "invalid query parameters")
```

**404:**

```go
return c.JSON(http.StatusNotFound, map[string]string{"message": "not found"})
```

**500** (generic client message):

```go
return internalError(c, "delete_items", err, "failed to delete items")
```

## Service authorization

```go
func (s *Service) Delete(ctx context.Context, userID, orgID, itemID int32) error {
    if err := s.assertMember(ctx, userID, orgID); err != nil {
        return err
    }
    // ... db call
}
```

Private `assert*` helpers keep auth in the service layer.

## pgtype usage

```go
db.CreateParams{
    Name:  "example",
    Notes: pgtype.Text{String: "note", Valid: true},  // NULL when Valid: false
}
```

## Pagination defaults

- `page` default 1 (1-based)
- `limit` default 20, max 100
- Invalid values → sentinel error in query parser

## Shared packages (monorepos)

Cross-app read logic may live in `packages/shared/`. Local services type-alias shared types and delegate reads; backend-only mutations stay local.

## Event logging fields (when structured logging exists)

```go
map[string]any{
    "event.name":    serviceLabel + ".domain.action",
    "operation":     "list_items",
    "success":       false,
    "error.message": err.Error(),
}
```

Never log secrets, JWTs, or full payloads.

## Config bool parsing

```go
enabled = v == "true" || v == "1" || v == "yes"
```

## Feature-derived config

```go
cfg.FeatureEnabled = cfg.ApiKey != "" && cfg.ApiSecret != ""
```

Enable when required keys present — avoid redundant `*_ENABLED` env unless needed.
