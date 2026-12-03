# defineTheme patterns (this repo)

## cloudTheme

`src/theme/cloudTheme.ts`:

- `extends: neutralTheme` from `@astryxdesign/theme-neutral/built`
- Typography: Geist body/heading, JetBrains Mono code
- Tokens sourced from `obsidianDark` palette via `darkPair()` helper (same hex for light+dark slots)

## Bridging legacy pages

`obsidianPageVars.ts` exposes CSS variables for bespoke `.css` layouts. Target state: tokens in `defineTheme`, pages use Astryx layout primitives.

## CLI-generated module vs hand-authored

| Approach | When |
|----------|------|
| `theme add` + `astryx-themes.ts` | Greenfield, multiple packaged themes |
| Hand `defineTheme` file + direct import in `Providers` | Single branded theme (current cloud app) |

Both are valid; do not duplicate — pick one source of truth for `Theme theme={...}`.

## Theme CSS imports

Package themes ship:

- `@astryxdesign/theme-neutral/theme.css`
- `@astryxdesign/theme-neutral/fonts.css`

Import via generated module when using `theme add`, or import explicitly in `main.tsx` / entry CSS when using `built` only.