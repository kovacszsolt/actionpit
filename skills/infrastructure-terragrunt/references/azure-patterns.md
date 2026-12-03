# Azure Terragrunt patterns (generic)

Adapt to discovered `infrastructure/azure/` layout.

## Layered stacks (typical order)

Foundation stacks often apply before apps:

1. Resource group
2. Log analytics (if used)
3. Key Vault
4. User-assigned identity
5. Container App Environment (or equivalent)
6. Per-app Container App stacks
7. Static Web App, storage, etc.

Use `dependencies { paths = [...] }` and `dependency` blocks with `mock_outputs` for partial plans.

## Include chain (container app example)

Leaf `terragrunt.hcl` often includes:

| Include | Role |
|---------|------|
| `root.hcl` | Remote state |
| `common.hcl` | Region, RG name, tags, generated provider |
| `container-secrets.hcl` | Key Vault store name → env var mapping |
| `container-env.hcl` (per app) | Non-secret env map |
| Shared `container-env.hcl` (parent) | CORS, shared literals |
| `registry.hcl` | ACR server, pull secret reference |

## Container App inputs (discover module contract)

Common `inputs` themes:

- `app_name`, `resource_group_name`, `location`
- `container_app_environment_id` from dependency
- `container_image`, `target_port`, ingress (external, transport)
- `health_check` paths aligned with app `/health` or `/ready`
- `min_replicas` / `max_replicas`, CPU/memory
- `user_assigned_identity_ids`
- `key_vault_secrets` + `container_secrets` + merged `container_env`
- `registry_*` for private ACR

## Key Vault integration

- Secrets stored in vault; Container App references via URI + managed identity
- `container-secrets.hcl` maps logical names to vault secret names and runtime env keys
- Never put secret **values** in `container-env.hcl`

## Operations

```bash
cd infrastructure/azure/<stack>
terragrunt plan
terragrunt apply
```

After module `ref` bump: plan all dependent stacks.