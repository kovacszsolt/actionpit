# Workflow patterns (generic)

## Triggers

```yaml
on:
  push:
    branches: [main]   # discover default branch
    paths:
      - "path/to/service/**"
      - ".github/workflows/<this-file>.yml"
  workflow_dispatch:
```

Keep `paths` narrow to avoid rebuilding unrelated artifacts.

## Job structure (Docker backend example)

| Job | Role |
|-----|------|
| `build-push` | checkout → version output → actionpit `azure-docker-build-push` |
| `publish-to-container-app` | optional; often `if: false` until release |
| `send_message_to_discord` | optional; `if: always()`; needs all prior jobs |

## Environments

```yaml
jobs:
  build-push:
    environment: common   # discover name
```

`environment` gates `vars` and `secrets` scoped to that GH environment.

## Permissions

```yaml
permissions:
  contents: read
  actions: write   # when workflow writes artifacts or caches
```

Principle of least privilege per job.

## Version stamping

Common pattern:

```yaml
- id: version
  run: echo "version_number=${PREFIX}${{ github.run_number }}" >> "$GITHUB_OUTPUT"
```

Prefix from `env:` block — discover.

## Outputs between jobs

```yaml
outputs:
  deploy_image: ${{ steps.build_push.outputs.deploy_image }}
```

Deploy job consumes `needs.build-push.outputs.*`.

## Frontend build pattern

- Pin package manager (e.g. pnpm version)
- `setup-node` with lockfile cache path
- Build-time env: `vars.*` for public config (`VITE_*`, `NEXT_PUBLIC_*`)
- Artifact upload → optional deploy job

## Notifications

Discord (or similar) composite with job results in `content:` — avoid secrets in message body.

## Prefer composites over inline bash

For registry login, docker build, ACA deploy: use **actionpit** composites when the repo already does — keeps workflows thin and consistent.