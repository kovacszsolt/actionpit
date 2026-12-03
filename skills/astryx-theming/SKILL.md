---
name: astryx-theming
description: Authors and wires Astryx themes — theme packages, defineTheme extensions, token tuples, Theme provider, and CLI theme add/use. Use when customizing look-and-feel, dark mode tokens, or migrating pages from ad-hoc CSS variables to Astryx tokens.
---

# Astryx — Theming

Apply and customize Astryx themes so components share tokens, radius, typography, and motion.

## When to use

- Pick or switch theme packages (neutral, gothic, etc.).
- Extend a package theme with `defineTheme({ extends: ... })`.
- Map brand palette → `--color-*` and layout tokens.
- Wire dark/light or forced mode on `<Theme>`.

## When not to use

- First-time install only → `astryx-setup`
- Page layout and component choice → `astryx-ui-building`
- `theme eject` / full fork unless explicitly requested

## Design sources

- Typography, spacing, density from `design/**/DESIGN.md` — **not** the Colors / hex sections for implementation.
- Map look-and-feel through `defineTheme` and Astryx theme editor — never paste HTML Tailwind palette into components.
- Page structure → `astryx-ui-building/references/design-layout-handoff.md`.

## Repository discovery

| What | Where to look |
|------|----------------|
| App theme module | `src/theme/*Theme.ts` |
| Theme provider | `src/Providers.tsx` |
| Legacy CSS var bridges | discover `*PageVars*` — migrate toward tokens |

Read `references/define-theme-patterns.md`.

## Workflow

### 1. Choose base theme

```bash
pnpm astryx theme list
pnpm add @astryxdesign/theme-neutral@<core-version>
pnpm astryx theme add neutral
```

Generated `astryx-themes.ts` exports `themes`, `defaultThemeSlug`, and CSS imports. Alternatively keep a hand-authored module (this repo uses `cloudTheme` directly).

### 2. Customize with defineTheme

Prefer **extending** a package built theme — do not copy token JSON by hand unless ejecting.

```tsx
import {defineTheme} from '@astryxdesign/core/theme';
import {neutralTheme} from '@astryxdesign/theme-neutral/built';

export const appTheme = defineTheme({
  name: 'my-app',
  extends: neutralTheme,
  radius: {base: 8, multiplier: 1},
  motion: {tempo: 1, character: 'crisp'},
  typography: { /* families, scale */ },
  tokens: {
    '--color-accent': ['var(--light-accent)', 'var(--dark-accent)'],
    '--color-background-body': ['var(--light-surface)', 'var(--dark-surface)'],
  },
});
```

Use real hex only inside theme authoring tools / editor — not in feature components.

**Dark/light tuples:** `[light, dark]` on token values; `<Theme mode="system" />` (default) follows OS.

**Single-mode apps:** duplicate the dark tuple entry for both slots, or set `mode="dark"` on `<Theme>`.

### 3. Map brand colors to tokens

Use semantic Astryx token names, not raw hex in components:

- Surfaces: `--color-background-body`, `--color-background-surface`, `--color-background-card`, `--color-background-muted`
- Text: `--color-text-primary`, `--color-text-secondary`, `--color-text-error`
- Borders: `--color-border`, `--color-border-emphasized`
- Actions: `--color-accent`, `--color-on-accent`

Run `pnpm astryx docs tokens` for the full set.

### 4. Component-wide restyles

For changing a component **everywhere**, use `defineTheme` **component overrides**, not page-level selectors. Run:

```bash
pnpm astryx component Button --detail full
pnpm astryx docs author-a-theme
```

### 5. Provider

```tsx
<Theme theme={appTheme} mode="system">
  {children}
</Theme>
```

Nest themes only when a subtree needs a different theme object.

### 6. Migrate legacy CSS variables

When a page uses custom properties (`obsidianPageVars`), plan to:

1. Move stable colors into `defineTheme` `tokens`.
2. Replace page `style={obsidianPageVars}` with Astryx layout components + `xstyle` (see `astryx-ui-building`).
3. Delete duplicate vars once tokens cover the same roles.

## Safety

- **`theme eject`** only on explicit user request — creates an independent fork.
- Do not change default theme slug in shared module without confirming impact on all routes.
- Keep theme package version in lockstep with `@astryxdesign/core`.

## Validation

- [ ] `cloudTheme` (or generated theme) types check with `pnpm typecheck`
- [ ] Accent, body background, and primary text visible on login + dashboard
- [ ] No hardcoded body background hex in `style.css` if `--color-background-body` should own it
- [ ] `pnpm astryx theme list` shows expected slugs when using CLI module

## Examples

- “Extend neutral with our obsidian palette.”
- “Add gothic theme for marketing pages only.”
- “Move login page CSS variables into defineTheme tokens.”