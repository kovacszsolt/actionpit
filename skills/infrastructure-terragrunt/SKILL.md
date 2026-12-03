---
name: infrastructure-terragrunt
description: Terragrunt IaC with external actionpit Terraform modules — remote state, includes, dependencies, Azure Container Apps, Key Vault env bindings, AWS stacks. Use for terragrunt plan/apply, new stacks, container env, or bumping toolkit module refs.
---

# Infrastructure — Terragrunt

Project-agnostic patterns for repos that keep IaC under `infrastructure/` and pull Terraform modules from a **shared toolkit** (typically **actionpit**).

## actionpit = Terraform modules (summary)

- **Not** local `modules/` — `terraform { source = "git::...//terraform/modules/..." }`
- App repo owns: Terragrunt includes, dependencies, `inputs`, env/secret HCL
- Details: `references/actionpit-toolkit.md`

## When to use

* Add or change Azure/AWS stacks
* Update Container App env or Key Vault bindings
* Bump toolkit `ref` after module changes
* Debug `terragrunt plan` / dependency graph

## When not to use

* Application source code (Go, Node, etc.)
* GitHub workflow YAML → `github-actions-pipelines`
* In-repo DB migrations

## Repository discovery (always first)

| What | How |
|------|-----|
| Stacks | `find infrastructure -name terragrunt.hcl` |
| State | Read `infrastructure/*/root.hcl` |
| Toolkit modules | `grep source infrastructure` |
| Secrets split | `*secrets*.hcl`, `*env*.hcl` |

Read `references/discovery-checklist.md` before editing.

## Typical layout (discover paths)

```
infrastructure/
  <cloud>/
    root.hcl              # remote backend
    common.hcl            # shared locals + provider generate
    <stack>/
      terragrunt.hcl      # includes + terraform source + inputs
  github/                 # optional — GH env sync scripts
```

Cloud folders are often `azure/`, `aws/` — names vary.

## New stack workflow

1. Copy structure from nearest sibling stack (same module type).
2. `include` root + common (+ app-specific env HCL files).
3. Set `dependencies` to foundation stacks.
4. Point `terraform.source` at toolkit module path — **do not** add local module copy.
5. Fill `inputs` from module docs in toolkit repo.
6. `terragrunt plan` → apply → commit lock file.

## Secrets vs plain env

See `references/container-app-env-split.md`. Never commit secret values.

## Commands

```bash
cd infrastructure/<cloud>/<stack>
terragrunt plan
terragrunt apply
terragrunt output
```

## References

| File | Topic |
|------|--------|
| `references/actionpit-toolkit.md` | Git module URLs, ref policy |
| `references/discovery-checklist.md` | Full discovery steps |
| `references/azure-patterns.md` | Includes, Container App, Key Vault |
| `references/aws-patterns.md` | S3 state, common AWS stacks |
| `references/container-app-env-split.md` | Env vs secrets |

## Sibling skill

**`github-actions-pipelines`** — when CI image names, registry, or GH environment vars must align with IaC.

## Safety

* No secret values in skill-driven edits or committed HCL
* Confirm target subscription/account before `apply`
* Ask before `destroy` on stateful resources