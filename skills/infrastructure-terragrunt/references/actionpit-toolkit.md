# External toolkit — actionpit (Terraform modules)

Many repos consume shared IaC from a **toolkit repository** (commonly named **actionpit**) instead of vendoring `terraform/modules/` locally.

## Terraform module source shape

```hcl
terraform {
  source = "git::https://github.com/<org>/actionpit.git//terraform/modules/<cloud>/<module-name>?ref=<branch-or-tag>"
}
```

| Part | Meaning |
|------|---------|
| `<org>/actionpit` | Toolkit git repo (discover org from existing stacks) |
| `//terraform/modules/...` | Submodule path inside that repo |
| `<cloud>` | e.g. `azure`, `aws` |
| `<module-name>` | e.g. `container-app`, `key-vault`, `resource-group` |
| `ref` | Branch (`main`) or semver tag (`v3.0.3`) — **discover** per stack |

## Rules

1. **Module logic lives in the toolkit** — the app repo holds Terragrunt wrappers: `include`, `dependency`, `inputs`.
2. **Changing module behavior** → change toolkit repo first, then bump `ref` in Terragrunt and re-plan.
3. **Changing only deployment values** (image, env, replicas) → usually `inputs` + HCL env files in the app repo only.
4. Do not duplicate a toolkit module as a local `modules/` copy unless the repo explicitly does so.

## Discovery

```bash
grep -r "terraform {" infrastructure --include "terragrunt.hcl"
grep -r "source.*actionpit" infrastructure
```

Build a mental map: stack directory → module path → `ref`.

## Common Azure module names (examples — verify in toolkit)

| Concern | Typical module path segment |
|---------|------------------------------|
| Resource group | `azure/resource-group` |
| Key Vault | `azure/key-vault` |
| Managed identity | `azure/user-assigned-identity` |
| Container App Environment | `azure/container-app-environment` |
| Container App | `azure/container-app` |
| Static Web App | `azure/static-web-app` |
| Storage account | `azure/storage-account` |

## Common AWS module names (examples)

| Concern | Typical module path segment |
|---------|------------------------------|
| Route53 | `aws/route53` |
| SES | `aws/ses` |
| Static website | `aws/static-website` |

## Composite actions (GitHub)

CI uses the **same toolkit** under `github/action/`. See **`github-actions-pipelines`** skill → `references/actionpit-toolkit.md`.

## Sibling skill

| Task | Skill |
|------|-------|
| Workflows, composite SHA pins | `github-actions-pipelines` |