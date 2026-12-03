---
name: taskfile
description: Creates and extends Taskfile.yml for go-task (taskfile.dev) — dev commands, monorepo dirs, dotenv/env, deps, includes, and validation. Use when adding a root Taskfile, standardizing `task` shortcuts, or replacing ad-hoc Makefile/justfile dev entrypoints in any repository.
---

# Taskfile (go-task)

Project-agnostic patterns for [Task](https://taskfile.dev): a root `Taskfile.yml` that gives developers short, documented commands (`task <name>`).

## When to use

* Bootstrap a new `Taskfile.yml` at repo root (or package subdirs).
* Add or rename tasks for local dev (servers, migrations, lint, test, docker).
* Merge scattered `Makefile` / `justfile` / `run.sh` flows into one discoverable surface.
* Wire `dotenv` / shared `env` for commands that need the same variables.

## When not to use

* CI-only automation that already lives in GitHub Actions (link from README instead unless the team wants `task ci-*` locally).
* Replacing language-native package scripts when the repo has no monorepo and no repeated multi-step flows (a single `npm run dev` may stay as-is).
* Production deployment orchestration (use infra/CI skills unless the user explicitly wants deploy tasks).

## Repository discovery (always first)

| What to find | Where to look |
|--------------|---------------|
| Existing Task | `Taskfile.yml`, `Taskfile.yaml`, `taskfile.yml`, `**/Taskfile*.yml` |
| Parallel tools | `Makefile`, `justfile`, `package.json` scripts, `run.sh` |
| Layout | top-level packages (`backend/`, `frontend/`, `apps/*`) |
| Env contract | `.env.example`, per-package `.env`, `docker-compose.yml` |
| Required CLIs | `README`, `go.mod`, `package.json`, `pnpm-workspace.yaml` |
| CI commands | `.github/workflows` — reuse same commands in tasks when sensible |

Read `references/discovery-checklist.md` before editing.

## Design principles

1. **Discoverable** — every task has `desc:`; run `task --list` to verify.
2. **Thin wrappers** — tasks call the repo's real commands (`go run`, `pnpm`, `docker compose`); do not reimplement business logic in shell heredocs.
3. **Scoped dirs** — use `dir:` for package-local tasks instead of long `cd` chains in `cmds`.
4. **Secrets** — prefer `dotenv:` files that are gitignored; document overrides in `desc` and `.env.example`; never commit real credentials into `Taskfile.yml`.
5. **Stable names** — use kebab-case task names; `default` (or `dev`) only when the repo agrees on one primary entrypoint.
6. **Idempotent docs** — if both Makefile and Task exist, either deprecate one in README or keep Task as the documented dev UX.

## Workflow

### A. Greenfield root Taskfile

1. Complete discovery checklist.
2. List 3–8 tasks the team runs daily (start/stop stack, migrate, test, lint).
3. Start from `templates/Taskfile.minimal.yml` or extend existing file — set `version: '3'`.
4. Add `dotenv:` only for paths that exist or will be created with `.env.example`.
5. Add package tasks with `dir:` + `desc` + minimal `cmds`.
6. Validate: `task --list` and run each new task once (or dry-run where destructive).

Follow `references/new-taskfile-checklist.md`.

### B. Extend existing Taskfile

1. Read current `Taskfile.yml` and keep naming/style consistent.
2. Prefer new task names over overloading ambiguous ones.
3. Use `deps:` when a task must run prerequisites (e.g. `deps: [migrate]`).
4. Use `includes` when the file grows past ~120 lines or packages need owned taskfiles — see `references/task-patterns.md`.

### C. Monorepo

* Root file: orchestration (`task backend`, `task frontend`, `task up`).
* Optional per-package `Taskfile.yml` + root `includes:` for large repos.
* Do not duplicate env in every subfile unless scopes differ.

## Output requirements

* Valid YAML, `version: '3'` at top.
* Each new/changed task has `desc`.
* README or existing dev docs mention `task --list` when Task is the primary entrypoint (only if user asked or repo already documents dev startup).
* No unrelated refactors to Makefile/CI unless requested.

## Validation

```bash
# from directory containing Taskfile.yml
task --version
task --list
task --summary <task-name>   # optional, when supported
```

Fix YAML indentation and unknown keys before finishing. If `task` is not installed, note it in the completion report (`brew install go-task` / https://taskfile.dev/installation/).

## References

| File | Topic |
|------|--------|
| `references/discovery-checklist.md` | Repo scan before writing tasks |
| `references/task-patterns.md` | dotenv, env, vars, deps, includes, platforms |
| `references/new-taskfile-checklist.md` | Greenfield and migration from Makefile |
| `templates/Taskfile.minimal.yml` | Starter skeleton |

## Sibling skills

* **`go-backend-env`** — env vars and `.env.example` for Go APIs.
* **`go-backend-migrations`** — migrate tasks and DATABASE_URL conventions.
* **`github-actions-pipelines`** — align local `task test` with CI jobs when useful.

## Safety

* Do not bake production secrets into `env:` blocks; use placeholders and dotenv.
* Confirm with the user before tasks that drop databases, force-push, or publish artifacts.
* `task` runs arbitrary shell — keep `cmds` readable and avoid `curl | bash` patterns.

## Example invocations

* “Create a general Taskfile.yml for this monorepo.”
* “Add `task test` and `task lint` that match CI.”
* “Replace our run.sh with Task tasks for backend and frontend.”