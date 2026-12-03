# New or migrated Taskfile — checklist

## Greenfield

- [ ] Discovery checklist completed
- [ ] `version: '3'` present
- [ ] `dotenv:` lists only existing or documented `.env` paths
- [ ] Each task has `desc`
- [ ] Package tasks use `dir:` where applicable
- [ ] No production secrets in committed `env:`
- [ ] `task --list` succeeds
- [ ] Smoke-run critical tasks (server, migrate, test) or document blockers

## Migrating from Makefile / run.sh

- [ ] Map each frequently used target/script to one task name (kebab-case)
- [ ] Preserve behavior (same flags, same working directory)
- [ ] Leave Makefile in place with comment pointing to Task **or** remove only if user requested
- [ ] Update README dev section to mention `task --list` when Task is primary

## Adding tasks to existing Taskfile

- [ ] Match indentation and key order style of existing file
- [ ] Avoid renaming tasks without user consent (breaks muscle memory)
- [ ] Add `deps` instead of copy-pasting prerequisite commands
- [ ] Re-run `task --list`

## Optional polish

- [ ] `default` task lists help or starts stack
- [ ] `task test` / `task lint` align with CI
- [ ] `includes:` when file exceeds ~120 lines or multiple owners

## Done report

Tell the user:

1. Task names added
2. Required env / docker prerequisites
3. Install hint if `task` missing
4. Any tasks not executed during validation and why