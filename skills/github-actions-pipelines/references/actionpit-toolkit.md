# External toolkit — actionpit (composite actions)

CI repos often call **composite GitHub Actions** from the same toolkit repository used for Terraform modules (**actionpit**).

## Composite `uses` shape

```yaml
- uses: <org>/actionpit/github/action/<composite-name>@<full-commit-sha>
  with:
    # inputs defined in actionpit action.yml — discover from composite or existing workflows
```

| Part | Meaning |
|------|---------|
| `<org>/actionpit` | Toolkit repo hosting composites |
| `github/action/<name>` | Path to composite action |
| `@<sha>` | **Full Git commit SHA** — required for supply-chain pinning |

## Pin policy

1. **Never** use `@main`, `@master`, or floating tags on actionpit composites in production workflows.
2. When bumping the toolkit: pick one commit SHA and update **every** actionpit `uses:` line in the repo to that SHA.
3. Third-party actions (checkout, setup-node, etc.) should also use full SHAs where repo policy requires it.

## Discovery

```bash
grep -r "actionpit/github/action" .github/workflows/
grep -r "uses:" .github/workflows/ | grep -v "^#"
```

List composite names in use; read matching workflows for `with:` contracts.

## Example composite families (names only — confirm in toolkit)

| Composite name | Typical role |
|----------------|----------------|
| `azure-docker-build-push` | Build Dockerfile, push to ACR/registry |
| `azure-container-app-deploy` | Deploy image to Azure Container App |
| `discord-deploy-notification` | Post job summary to Discord webhook |
| `frontend-s3-deploy` | Upload static assets to S3 (or similar) |

Inputs/outputs are defined in the toolkit — copy from an existing workflow or read `action.yml` in actionpit.

## Terraform modules (IaC)

Same toolkit hosts `terraform/modules/`. See **`infrastructure-terragrunt`** skill → `references/actionpit-toolkit.md`.

## Aligning CI with IaC

When changing:

- Container image repository or tag pattern → grep workflows for `IMAGE_NAME`, `REGISTRY`
- App env vars → GH `vars` / `secrets` and infra `container-env.hcl`
- Deploy targets → `app_name`, resource group vars

Always **discover** names in the target repo; do not assume naming conventions.

## Sibling skill

| Task | Skill |
|------|-------|
| Terragrunt, Key Vault, Container App | `infrastructure-terragrunt` |