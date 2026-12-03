# New workflow checklist

## 1. Scope

- [ ] One workflow per deployable unit (service, frontend, proxy) unless repo standard says otherwise
- [ ] `paths` includes all code + shared packages that affect the artifact
- [ ] Include self-path so workflow edits re-trigger validation

## 2. Triggers

- [ ] `push` to default branch with narrow `paths`
- [ ] `workflow_dispatch` for manual runs

## 3. Jobs

- [ ] Build job with minimal `permissions`
- [ ] `environment` set for vars/secrets access
- [ ] Deploy job optional; document if `if: false` by default
- [ ] Notification job `if: always()` when using team alerts

## 4. actionpit composites

- [ ] Use `azure-docker-build-push` (or appropriate composite) — not ad-hoc docker login bash
- [ ] Pin **full SHA** on every actionpit `uses:`
- [ ] Match SHA across all workflows in the same bump
- [ ] Read `references/actionpit-toolkit.md` for composite names

## 5. Other actions

- [ ] Pin checkout/setup actions per repo policy (SHA preferred)
- [ ] Comment tag version next to SHA if team convention requires

## 6. Registry / image

- [ ] `REGISTRY` and `IMAGE_NAME` env vars align with IaC / ACR (discover grep)
- [ ] `DOCKERFILE` and `BUILD_CONTEXT` correct for monorepo root builds

## 7. GitHub configuration

- [ ] New `vars` / `secrets` added to `*.example.json` and synced via script
- [ ] Environment exists in GitHub (or script uses `--create-environment`)

## 8. Validation

- [ ] Dry-run workflow on branch
- [ ] Secret scan / CI still green
- [ ] Document any manual deploy enable step (`if: false` removal)