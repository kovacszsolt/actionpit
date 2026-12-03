# Taskfile — patterns (Task v3)

Reference for go-task syntax used in project-agnostic Taskfiles.

## Minimal task

```yaml
tasks:
  lint:
    desc: Run linters for the whole repo
    cmds:
      - npm run lint
```

## Package-scoped (`dir`)

```yaml
  backend:
    desc: Start API server (requires DB)
    dir: backend
    cmds:
      - go run ./cmd/server
```

## Shared environment

**dotenv** — load files in order (later overrides earlier):

```yaml
dotenv:
  - .env
  - backend/.env
```

**env** — static map for dev-only non-secrets (document in `.env.example`):

```yaml
env:
  LOG_LEVEL: debug
```

Tell developers to override via shell or `.env`, not by editing committed secrets in `Taskfile.yml`.

## Variables (`vars`)

```yaml
vars:
  GO_VERSION: 1.22

tasks:
  version:
    cmds:
      - echo "{{.GO_VERSION}}"
```

Use for repeated paths or tool versions; avoid duplicating long connection strings—prefer `DATABASE_URL` in dotenv.

## Dependencies (`deps`)

```yaml
  serve:
    desc: Run server after migrations
    deps: [migrate-up]
    dir: backend
    cmds:
      - go run ./cmd/server
```

`deps` run in parallel by default; use `deps` with ordered flows or a dedicated meta-task when order matters.

## Multiple commands

Sequential by default:

```yaml
cmds:
  - docker compose up -d db
  - go run ./cmd/migrate
```

## Platform-specific

```yaml
  open-docs:
    desc: Open local API docs
    cmds:
      - cmd: open http://localhost:8080/swagger
        platforms: [darwin]
      - cmd: xdg-open http://localhost:8080/swagger
        platforms: [linux]
```

## Includes (split taskfiles)

Root:

```yaml
version: '3'

includes:
  backend:
    taskfile: backend/Taskfile.yml
    dir: backend
  frontend:
    taskfile: frontend/Taskfile.yml
    dir: frontend
```

Invoke: `task backend:serve` (namespace = include key).

## `default` task

```yaml
  default:
    desc: Show help or run main dev stack
    cmds:
      - task --list
```

Or delegate: `cmds: [task: dev]` when `dev` is defined.

## Common anti-patterns

| Avoid | Prefer |
|-------|--------|
| `cd foo && bar` in every task | `dir: foo` |
| Huge inline scripts | script file in `scripts/` + one-line `cmds` |
| Secret JWT/API keys in `env:` | dotenv + `.env.example` |
| 30 one-off tasks with no `desc` | fewer tasks with clear `desc` |
| Different test command than CI | same command string as workflow job |

## Monorepo root orchestration (example shape)

```yaml
version: '3'

dotenv:
  - .env

tasks:
  default:
    desc: List available tasks
    cmds:
      - task --list

  backend:
    desc: Start backend dev server
    dir: backend
    cmds:
      - go run ./cmd/server

  frontend:
    desc: Start frontend dev server
    dir: frontend
    cmds:
      - pnpm dev
```

Adapt package manager and paths from discovery — do not assume Go/Vite unless the repo uses them.