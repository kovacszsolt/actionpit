# Container App environment split

Keep **sensitive** and **non-sensitive** configuration in separate HCL/JSON layers.

## Plain environment (non-secret)

File pattern: `container-env.hcl`, `container-env-*.hcl`, or merged `locals.container_env`.

Typical contents:

- `PORT`, service name, feature flags
- Public URLs (`API_BASE_URL`, `FRONTEND_BASE_URL`)
- CORS allowlist (comma-separated or list joined to string)
- Database host/name/user/sslmode — **not** password
- OAuth **client IDs** (public identifiers)
- Telemetry app names (non-secret)

## Secrets (Key Vault)

File pattern: `container-secrets.hcl`.

Two maps (names vary by repo):

1. **Vault secret name** in Key Vault (e.g. hyphenated uppercase)
2. **Container App env var name** at runtime (e.g. `POSTGRES_DATABASE_PASSWORD`)

Bindings are resolved at deploy time via managed identity — values never appear in git.

## Key Vault bulk secrets

Some repos maintain `secrets.example.json` next to Key Vault stack:

- Keys only in git; values filled locally or via pipeline
- Never commit populated `secrets.json`

## Checklist when adding an env var

| Sensitive? | Where |
|------------|--------|
| No | `container-env.hcl` + app `.env.example` if needed |
| Yes | Key Vault secret + `container-secrets.hcl` binding + GH `secrets.*` if CI needs it |

Regenerate or apply Terragrunt after HCL changes; restart/revise Container App revision as required.