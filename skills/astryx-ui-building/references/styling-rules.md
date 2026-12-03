# Astryx styling rules (summary)

Source: `pnpm astryx docs styling` and sub-guides.

| Rule | Detail |
|------|--------|
| `xstyle` | Only values from `stylex.create()` |
| Tokens | `spacingVars`, `colorVars` from `@astryxdesign/core/theme/tokens.stylex` |
| Hover | `@media (hover: hover)` for hover styles |
| State | `xstyle={[base, isActive && activeStyle]}` |
| External CSS | May target `.astryx-*[data-variant=...]`; prefer theme overrides for global changes |
| className | Allowed for Tailwind/custom CSS bridges — same token semantics |
| Button `::before` | Do not style press pseudo via xstyle/className; style children instead |

## Anti-patterns

- Raw px/hex in feature code when a token exists
- Barrel import from `@astryxdesign/core` for many components
- Inline `style={{ display: 'flex', ... }}` on new Astryx-first pages
- Multiple primary buttons in one view