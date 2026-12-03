# Terragrunt discovery checklist

Run in the **target repository** before changing IaC.

## 1. Layout

```bash
find infrastructure -name "terragrunt.hcl" 2>/dev/null | head -20
find infrastructure -name "root.hcl" 2>/dev/null
find infrastructure -name "common.hcl" 2>/dev/null
```

Note cloud split: `infrastructure/azure/`, `infrastructure/aws/`, etc.

## 2. Remote state

Read each `root.hcl`:

- Backend type (`azurerm`, `s3`, …)
- State key pattern (`path_relative_to_include()` is common)

## 3. Module sources

```bash
grep -h "source" infrastructure/**/terragrunt.hcl 2>/dev/null | sort -u
```

- Local path vs `git::` toolkit
- If toolkit: record `ref` per stack

## 4. Includes and dependencies

Pick one **leaf** stack (e.g. container app) and read:

- `include` blocks (`root`, `common`, env-specific `*.hcl`)
- `dependencies` + `dependency` blocks
- `mock_outputs` for plan without full graph

## 5. Secrets vs config

```bash
find infrastructure -name "*secrets*.hcl" -o -name "*env*.hcl" 2>/dev/null
```

Separate Key Vault bindings from plain env locals.

## 6. Lock files

`.terraform.lock.hcl` per stack — commit after provider upgrades.

## 7. Related CI

If pipelines deploy what you change:

- Discover image names / registry in workflows (grep) — use **`github-actions-pipelines`** skill