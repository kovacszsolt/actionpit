# Taskfile — discovery checklist

Run before creating or extending `Taskfile.yml` in any repository.

## 1. Existing Task setup

```bash
ls -la Taskfile.yml Taskfile.yaml taskfile.yml 2>/dev/null
find . -maxdepth 3 -name 'Taskfile*.yml' -o -name 'Taskfile*.yaml' 2>/dev/null | head -20
```

Note: `version`, `includes`, global `env`, `dotenv` paths.

## 2. Competing dev entrypoints

```bash
ls Makefile justfile run.sh dev.sh 2>/dev/null
rg -l '"scripts"' package.json 2>/dev/null
```

Decide: complement, migrate, or leave parallel — document in README only when Task becomes primary.

## 3. Repository layout

| Pattern | Task shape |
|---------|------------|
| Single app at root | flat `tasks:` |
| `backend/` + `frontend/` | root orchestration + `dir:` per package |
| `apps/*` or `packages/*` | consider `includes:` per app |
| Polyglot without shared root | optional Taskfile per package only |

## 4. Environment

- `.env.example` at root and per package
- Variables required for `go run`, DB migrate, Vite proxy
- Whether dev defaults belong in `Taskfile.yml` `env:` (non-secret only) vs `dotenv:`

Never copy production credentials into the taskfile.

## 5. Commands to wrap (prioritize)

Typical candidates:

- API server (`go run ./cmd/...`, `uvicorn`, etc.)
- Frontend dev server (`pnpm dev`, `npm run dev`)
- Database: `docker compose up`, migrate up/down
- Codegen: `sqlc generate`, `openapi` generate
- Quality: `go test ./...`, `pnpm lint`, `cargo test`

Pick commands already used in README or CI.

## 6. CI parity (optional)

```bash
ls .github/workflows/
```

If CI runs a fixed test/lint command, prefer the same string in `task test` / `task lint` to reduce drift.

## 7. Tool availability

Confirm CLIs exist or document install:

- `task` (go-task)
- language toolchain (`go`, `node`/`pnpm`, etc.)
- `docker` / `docker compose` when tasks start infra

## 8. Naming collisions

Avoid task names that shadow shell builtins or common binaries unless intentional (`test`, `build` are fine in Task context).

Prefer explicit names: `seed-admin`, `migrate-up`, `frontend-dev`.