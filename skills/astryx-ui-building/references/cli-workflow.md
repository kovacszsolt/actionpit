# Astryx CLI workflow

Run from frontend root with `pnpm astryx` (after `astryx-setup` adds the script) or:

```bash
pnpm dlx @astryxdesign/cli@<core-version> <command>
```

## Page building sequence

| Step | Command |
|------|---------|
| Playbook | `build` |
| Match template + components | `build "your idea"` |
| Write template file | `template <Name> <path>` |
| Block example | `template <BlockName>` |
| Component API | `component <Name>` / `--detail full` |
| Lookup anything | `search <query>` |

## Docs index

```bash
pnpm astryx docs use-a-theme
pnpm astryx docs styling
pnpm astryx docs styling-basics
pnpm astryx docs tokens
pnpm astryx docs author-a-theme
```

## JSON for agents

```bash
pnpm astryx build "analytics dashboard" --json
```

Use when chaining automated scaffolding steps.