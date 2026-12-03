# GitHub environments and secrets

## Concepts

| Kind | In workflow | Source |
|------|-------------|--------|
| Variables | `${{ vars.NAME }}` | GH environment or repo variables |
| Secrets | `${{ secrets.NAME }}` | GH environment or repo secrets |

Environment-scoped values are resolved from the job's `environment:` field.

## Repo-managed sync (pattern)

Some repos store **templates** under `infrastructure/github/`:

```
infrastructure/github/
  environments/
    <env>/
      vars.example.json
      secrets.example.json
  set-environment-config.sh
```

Workflow:

1. Copy `*.example.json` to `vars.json` / `secrets.json` locally.
2. Fill values offline — **never commit** populated secrets files (gitignore).
3. Run sync script with `gh` CLI authenticated.

Discover exact script flags (`--dry-run`, `--repo`, `--create-environment`).

## Naming

Use names that match workflow references:

- `vars.ACR_USERNAME`, `secrets.ACR_PASSWORD`
- `vars.AZURE_SUBSCRIPTION_ID`, `secrets.AZURE_CREDENTIALS`
- Frontend build: `vars.GOOGLE_CLIENT_ID` (public), secrets for tokens

When adding a new `vars.FOO` in YAML, add `FOO` to the appropriate `vars.example.json`.

## Safety

* Never log secrets in workflow `run:` steps
* Never commit real `secrets.json`
* Rotate credentials when leaked
* `secrets.GITHUB_TOKEN` is automatic — do not duplicate

## IaC alignment

Container App secret env vars often mirror Key Vault + GH secrets used at build/deploy time. Use **`infrastructure-terragrunt`** for runtime secret bindings on Azure.