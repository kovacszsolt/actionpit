# Astryx bootstrap checklist

## ai-monitor cloud frontend (current)

| Item | Status / path |
|------|----------------|
| Core + theme-neutral | `apps/cloud/frontend/package.json` |
| `<Theme>` | `src/Providers.tsx` → `cloudTheme` |
| Custom theme | `src/theme/cloudTheme.ts` (`defineTheme`, extends `neutralTheme`) |
| Global CSS | `src/style.css` — **add** `@import` reset + astryx if not present |
| CLI in package.json | **add** `"astryx"` script when introducing CLI as dep |
| Login / dashboard | Custom CSS pages — migrate gradually via `astryx-ui-building` |

## Commands (from frontend root)

```bash
pnpm astryx component              # list imports
pnpm astryx component Button       # props + examples
pnpm astryx docs use-a-theme
pnpm astryx docs styling
pnpm astryx build "login"          # template + component hints
```

## Peer dependency failure

If install fails on React version, bump `react` and `react-dom` to 19+ before adding Core.

## pnpm

Use `pnpm add` / `pnpm dlx @astryxdesign/cli@<version>` with the same version as Core in lockfile.