---
name: astryx-setup
description: Bootstraps and validates Astryx (@astryxdesign/core) in React 19 apps — packages, base CSS, Theme provider, CLI, and upgrades. Use when adding Astryx to a project, fixing missing reset/styles, or aligning Vite/SPA setup with official getting-started guidance.
---

# Astryx — Project setup

Install and wire [Astryx](https://astryx.atmeta.com/docs/getting-started) so components, tokens, and themes work in the app.

## When to use

- New React 19 frontend needs the design system.
- Missing `@astryxdesign/core` reset/base styles or `<Theme>` wrapper.
- Add `@astryxdesign/cli` script or run `init` / `upgrade`.
- User mentions Astryx, Artex, or `@astryxdesign/*`.

## When not to use

- Customizing tokens or `defineTheme` → `astryx-theming`
- Building screens from templates/components → `astryx-ui-building`
- Backend or non-React work

## Repository discovery

| What | Where to look |
|------|----------------|
| Frontend root | e.g. `apps/cloud/frontend/` |
| Package manager | `package.json` `packageManager` (this repo: **pnpm**) |
| App entry | `src/main.tsx` — imports global CSS, wraps `Providers` |
| Theme provider | `src/Providers.tsx` — `<Theme theme={...}>` |
| Local theme | `src/theme/*Theme.ts` — `defineTheme({ extends: ... })` |
| Path alias | `tsconfig` — e.g. `@/` |
| Design refs (optional) | `design/<product>/` — see `astryx-ui-building/references/design-layout-handoff.md` |

Read `references/bootstrap-checklist.md` before changing dependencies or entry files.

**This workspace:** `go-backend-architecture/references/this-repo-layout.md`.

## Requirements

- `react` and `react-dom` **>= 19.0.0** (peer deps of Core).
- `@stylexjs/stylex` alongside `@astryxdesign/core`.
- At least one theme package (e.g. `@astryxdesign/theme-neutral`) **same minor** as Core.

## Workflow

### 1. Dependencies

From the frontend root (use the repo’s package manager):

```bash
pnpm add @astryxdesign/core @stylexjs/stylex @astryxdesign/theme-neutral @astryxdesign/cli
```

Pin Core and theme packages to the **same version** (e.g. `0.7.17`). On pnpm, if releases are held back, consider `minimumReleaseAgeExclude: ['@astryxdesign/*']` in workspace config.

### 2. CLI script (recommended)

Add to `package.json`:

```json
"scripts": {
  "astryx": "node node_modules/@astryxdesign/cli/clients/cli/bin/astryx.mjs"
}
```

Agents should prefer `pnpm astryx` (or `pnpm exec @astryxdesign/cli`) over ad-hoc `npx` so the project version is used.

### 3. Agent cheat sheet (optional)

```bash
pnpm astryx init
```

Adds `AGENTS.md` / pointers for AI workflows. Use `init --all` for theme and page-building doc links. Non-interactive — safe in CI.

### 4. Base CSS

In the global CSS imported from `main.tsx` (before app styles):

```css
@import '@astryxdesign/core/reset.css';
@import '@astryxdesign/core/astryx.css';
```

Cascade layers: reset is `@layer reset`, base is `@layer astryx-base`. If the app has legacy global CSS, declare `@layer` order explicitly. Before mixing Tailwind or another reset, read:

```bash
pnpm astryx docs migration/migration-setup
```

### 5. Theme at app root

Wrap the router (or app) once:

```tsx
import {Theme} from '@astryxdesign/core/theme';
import {cloudTheme} from '@/theme/cloudTheme';

export function Providers({children}: {children: React.ReactNode}) {
  return <Theme theme={cloudTheme}>{children}</Theme>;
}
```

Use a **theme object** from `defineTheme` or generated `astryx-themes` — not a string slug.

### 6. Theme package CSS (when using `theme add`)

After `pnpm astryx theme add neutral`, import theme production + font CSS from the generated module paths (see `astryx-theming`). Custom `defineTheme` + `neutralTheme` builds may still need neutral `theme.css` if tokens are not fully overridden.

### 7. Validate

```bash
pnpm typecheck
pnpm build
```

Visually confirm one screen: typography, button, and focus ring look like Astryx (not unstyled HTML).

## Upgrade

Upgrade **all** `@astryxdesign/*` packages in one command, then:

```bash
pnpm astryx upgrade --from <previous-core-version> --apply
```

## Safety

- Do not commit `.env` or secrets when adding env-based font URLs.
- Do not run `theme eject` unless the user asks for a forked theme source.
- Ask before changing the app’s default theme package when multiple themes are listed.

## Validation checklist

- [ ] React 19 in dependencies
- [ ] Core + StyleX + theme package versions aligned
- [ ] `reset.css` + `astryx.css` imported
- [ ] `<Theme theme={themeObject}>` at root
- [ ] `pnpm typecheck` passes
- [ ] CLI reachable via `pnpm astryx component Button`

## Examples

- “Add Astryx to the cloud Vite frontend.”
- “We’re missing design system base styles — fix setup.”
- “Upgrade @astryxdesign packages to latest safely.”

Official docs: https://astryx.atmeta.com/docs/getting-started