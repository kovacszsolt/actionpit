# GitHub Actions discovery checklist

## 1. Workflows

```bash
ls .github/workflows/
```

For each workflow note: `on` triggers, `paths`, jobs, `environment`.

## 2. Actionpit composites

```bash
grep -r "actionpit/github/action" .github/workflows/
```

Record composite names and pinned SHAs — they should match across workflows at a given toolkit version.

## 3. Third-party actions

```bash
grep "uses:" .github/workflows/*.yml
```

Note pin style (SHA vs major version tag). Follow repository security policy (e.g. gitleaks, secret scanning).

## 4. Environments

```bash
gh api repos/{owner}/{repo}/environments 2>/dev/null || true
```

Or discover names from `environment:` keys in YAML (`common`, `frontend`, `backend`, etc.).

## 5. Environment source of truth in repo

```bash
ls infrastructure/github/environments 2>/dev/null
ls infrastructure/github/*.sh 2>/dev/null
```

Look for `vars.example.json`, `secrets.example.json`, `set-environment-config.sh`.

## 6. Path filters

Ensure `paths:` blocks cover all directories that should trigger the workflow (app **and** shared packages if monorepo).

## 7. Deploy toggles

Search for `if: false` on deploy jobs — build-only default is common; enable deploy deliberately.