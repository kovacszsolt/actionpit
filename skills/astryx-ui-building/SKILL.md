---
name: astryx-ui-building
description: Builds and refactors React UI with Astryx — CLI page templates, per-component imports, layout primitives, StyleX xstyle, and on-system rules. Use when implementing screens, replacing raw div/CSS layouts, or looking up component props via @astryxdesign/cli.
---

# Astryx — UI building

Implement pages and features with Astryx components, templates, and tokens — not ad-hoc HTML layout.

## When to use

- New page (login, dashboard, settings, tables).
- Refactor custom CSS layouts to Astryx `VStack` / `HStack` / `Grid` / `Card`.
- Look up component API, blocks, or page templates.
- Style overrides with StyleX `xstyle`.

## When not to use

- Install base CSS or Theme wrapper only → `astryx-setup`
- Token palette / `defineTheme` only → `astryx-theming`
- Data fetching, routes, auth → `frontend-architecture.mdc`; Google GIS → `google-sign-in`

## Design handoff (required for login / app chrome)

Read **`references/design-layout-handoff.md`** before implementing login or authenticated shells.

- Structure from `design/**/code.html`; **no hex palette** from HTML or `DESIGN.md` Colors.
- Login: centered card + hero + identity row (Google → `google-sign-in`).
- Signed-in pages: **top header + left nav + right content** — not dashboard HTML top-tab nav.

## Astryx on-system rules (enforce)

From the official build playbook (`pnpm astryx build`):

1. **Start from a page template** — `pnpm astryx build "<description>"` then scaffold with `pnpm astryx template <name> <path>`.
2. **Layout:** no raw `<div>` stacks for structure — use `VStack`, `HStack`, `Grid`, `Stack`, `Card`, `AppShell`, etc.
3. **No inline `style={{}}` for layout** — use component props; use tokens / `xstyle` for customization.
4. **Imports:** one component per entry path, e.g. `import {Button} from '@astryxdesign/core/Button'` — never barrel-import all of Core.
5. **Keep template spacing frame** — replace data, copy, and sections; do not throw away gap/padding rhythm.
6. **Existing pages:** keep the page file; add Astryx components inside sections; read block examples when needed.

Read `references/design-layout-handoff.md`, `references/cli-workflow.md`, and `references/styling-rules.md`.

## Repository discovery

| What | Where to look |
|------|----------------|
| Frontend root | `package.json`, `src/main.tsx` |
| Feature pages | `src/features/*/pages/` |
| Feature components | `features/*/components/` |
| Design wireframes | `design/<product>/` — structure only |
| Authenticated shell | `*ShellLayout*` or router layout |
| Loading/error | `frontend-architecture.mdc` |

**This workspace:** `go-backend-architecture/references/this-repo-layout.md` (frontend section).

Layering unchanged: pages thin → hooks → `api/`; Astryx is presentation only.

## Workflow

### 1. Plan the screen

```bash
pnpm astryx build "cloud dashboard with metrics"
pnpm astryx template --list --type page
pnpm astryx search metric
```

Note suggested template, components, and block examples.

### 2. Scaffold (greenfield)

```bash
pnpm astryx template <TemplateName> src/features/<feature>/pages/<Name>Page.tsx
```

Adapt imports to project alias (`@/`). Wrap exported page content in existing `Providers` / router — do not nest extra `<Theme>`.

### 3. Component reference

Before using an unfamiliar component:

```bash
pnpm astryx component DataTable
pnpm astryx component DataTable --detail full
pnpm astryx component Button --props
```

Use **Button** for actions, **href + as** for router links when docs recommend links over buttons for navigation.

### 4. Layout sketch (typical)

```tsx
import {VStack} from '@astryxdesign/core/VStack';
import {HStack} from '@astryxdesign/core/HStack';
import {Card} from '@astryxdesign/core/Card';
import {Button} from '@astryxdesign/core/Button';

export function ExampleSection() {
  return (
    <VStack gap={4} padding={4}>
      <Card>
        <HStack gap={2} align="center">
          <Button label="Save" variant="primary" clickAction={save} />
        </HStack>
      </Card>
    </VStack>
  );
}
```

Discover exact prop names from CLI — do not guess variant enums.

### 5. Styling overrides

```tsx
import * as stylex from '@stylexjs/stylex';
import {spacingVars, colorVars} from '@astryxdesign/core/theme/tokens.stylex';

const styles = stylex.create({
  panel: {
    padding: spacingVars['--spacing-4'],
    backgroundColor: colorVars['--color-background-muted'],
  },
});

<Card xstyle={styles.panel} />
```

Rules:

- `xstyle` accepts only `stylex.create()` results — not inline objects or class strings.
- Hover styles behind `@media (hover: hover)`.
- Prefer `xstyle={[base, condition && active]}` over toggling classes on Astryx components.
- Global component restyle → `defineTheme` overrides (`astryx-theming`).

### 6. Migrate legacy CSS pages (login / dashboard)

Order of operations:

1. Identify sections (hero, metrics, error banner) in existing `.css`.
2. Map each section to template/block or `VStack`/`Card` structure.
3. Replace `<button className="...">` with `Button` / `IconButton` where appropriate.
4. Move colors to theme tokens; shrink page CSS to zero or scoped exceptions.
5. Run `pnpm typecheck` and manual visual check against `design/cloud/*.html` if present.

### 7. UX states

Keep loading, error, and empty handling from hooks — use Astryx `Banner`, `Alert`, or patterns from block examples; wire `role="alert"` for errors.

## Validation

- [ ] Per-component import paths (tree-shaking friendly)
- [ ] No new giant page-only CSS unless justified
- [ ] `pnpm typecheck` clean
- [ ] Loading / error / empty preserved on data pages
- [ ] Primary action: at most one `variant="primary"` per view

## Safety

- `pnpm astryx template` **writes files** — confirm target path; do not overwrite without user intent.
- Destructive actions: use `variant="destructive"` only with confirmation UX.

## Examples

- “Rebuild login with Astryx matching design/cloud/login_page.”
- “What component should we use for tenant user table?”
- “Replace dashboard metric cards with Astryx Card + tokens.”