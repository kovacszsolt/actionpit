---
name: github-actions-pipelines
description: GitHub Actions CI/CD with actionpit composite actions — path filters, SHA-pinned uses, environments, Docker build/push, frontend build, optional deploy and notifications. Use when adding or changing workflows or syncing GH environment vars and secrets.
---

# GitHub Actions — pipelines

Project-agnostic CI/CD for repos that use **actionpit composite actions** (`<org>/actionpit/github/action/*@<sha>`) alongside standard GitHub Actions.

## actionpit = composite actions (summary)

- Build, deploy, and notify steps often come from the **toolkit repo**, not inline shell
- Pin **full commit SHA** on every actionpit `uses:`
- Details: `references/actionpit-toolkit.md`
- Terraform modules from same toolkit → **`infrastructure-terragrunt`**

## When to use

* Add or change `.github/workflows/*.yml`
* Bump actionpit composite SHAs
* Wire `vars` / `secrets` / GH environments
* Path filters for monorepo packages

## When not to use

* Terragrunt / Azure resource definitions
* Application business logic tests (unless workflow-only)

## Repository discovery (always first)

| What | How |
|------|-----|
| Workflows | `ls .github/workflows/` |
| Composites | `grep actionpit/github/action .github/workflows` |
| Env sync | `infrastructure/github/` if present |
| Pins | `grep uses: .github/workflows` |

Read `references/discovery-checklist.md`.

## Workflow anatomy (pattern)

1. **Trigger:** `push` + `paths` + `workflow_dispatch`
2. **Build job:** checkout → version stamp → **actionpit composite** (e.g. docker build-push)
3. **Deploy job:** optional; may be `if: false` until release
4. **Notify job:** optional; `if: always()` with composite notifier

See `references/workflow-patterns.md`.

## Environments

Jobs set `environment: <name>` to resolve `vars.*` and `secrets.*`.

Sync from repo templates via `gh` CLI scripts — see `references/environments-and-secrets.md`. Never commit real secrets files.

## Pin policy

- actionpit: **SHA only** on `uses:`
- Bump toolkit → update all actionpit lines to one new SHA
- Third-party actions: follow repo security standard (prefer SHA)

## New workflow

Follow `references/new-workflow-checklist.md`.

## References

| File | Topic |
|------|--------|
| `references/actionpit-toolkit.md` | Composite paths, pin policy, example names |
| `references/discovery-checklist.md` | Repo discovery |
| `references/workflow-patterns.md` | Jobs, outputs, frontend pattern |
| `references/environments-and-secrets.md` | vars/secrets sync |
| `references/new-workflow-checklist.md` | Adding a workflow |

## Sibling skill

**`infrastructure-terragrunt`** — Container App env, Key Vault, images referenced in deploy steps.

## Safety

* No secrets in workflow logs or committed JSON
* Review `permissions` on each job
* Do not disable secret scanning without explicit approval