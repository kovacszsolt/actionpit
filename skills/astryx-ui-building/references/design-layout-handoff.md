# Design layout handoff (structure without palette)

Use static HTML under `design/<product>/` as a **wireframe**. Implement with Astryx components and **theme tokens** — do not copy hex values or Tailwind color utilities from HTML into production code.

## Sources

| File | Use |
|------|-----|
| `design/.../login_page/code.html` | Login region structure (`shell-type` often `web_blank`) |
| `design/.../dashboard/code.html` | Page **content** blocks (metrics, tables) — not global app chrome |
| `design/.../DESIGN.md` | Typography, spacing rhythm, density, radii — skip **Colors** section for implementation |
| App shell in code | Authenticated layout component (discover `*ShellLayout*`) |

**Rule:** Structure from HTML; color/contrast from `defineTheme` / `var(--color-*)` / Astryx props.

## Workflow

1. Read HTML — list regions (header, card, form, divider, grid), not class names.
2. Note `meta name="shell-type"` when present.
3. Map regions to Astryx (`VStack`, `HStack`, `Grid`, `Card`, `LayoutHeader`, `LayoutContent`).
4. Run `pnpm exec astryx template` or block examples for dense sections.
5. Self-check: no raw layout `div`s; no hardcoded `#hex` / `px` for theme colors.

## Login screen structure (required rhythm)

Applies when the product uses a centered sign-in (GIS or password):

```text
viewport (centered, min-height full)
  optional: non-interactive background layers
  card (max-width ~ lg)
    optional top accent line (token border)
    hero (centered column)
      icon / logo slot
      optional metadata chip row
      headline
      subtitle (max-width)
    primary actions (fields or SSO — product-specific)
    divider + label ("or continue with …")
    identity provider row (e.g. Google GIS)
    footer / legal (if in design)
```

Product may omit fields not shipped (e.g. email/password) but keep **hero + card + divider + identity CTA** when design shows it.

Google placement → `google-sign-in` skill.

## Authenticated app shell (required)

All signed-in “system” pages share one chrome:

```text
+----------------------------------------------------------+
|  TOP HEADER (full width): brand, context, user actions   |
+----------+-----------------------------------------------+
|  LEFT    |  RIGHT CONTENT (scrollable)                    |
|  NAV     |  page-specific: titles, filters, tables…       |
|          |  <Outlet />                                   |
+----------+-----------------------------------------------+
```

- Implement with `Grid` + full-width header span + fixed-width side nav + main content.
- **Do not** use dashboard design HTML **top tab navigation** as the app shell — internal navigation lives in the **left menu**.
- New features only change the right-hand outlet content (`frontend-architecture.mdc`).

## Shell types (design HTML meta)

| `shell-type` | Meaning |
|--------------|---------|
| `web_blank` | Centered login / marketing — no app chrome |
| `web_standard` | Full app pages — use fixed shell; HTML may prototype header tabs — ignore for nav |

## Checklist before merge

- [ ] Login matches region outline above (or documented exception)
- [ ] Authenticated routes use shared shell layout
- [ ] No palette copied from `DESIGN.md` Colors or Tailwind config in TSX
- [ ] Loading / error / empty on data pages
- [ ] `astryx doctor` if scaffolded from template

## This workspace

| Piece | Path |
|-------|------|
| Login reference | `design/cloud/login_page/code.html` |
| Shell | `apps/cloud/frontend/src/features/dashboard/layout/DashboardShellLayout.tsx` |
| Side nav | `features/dashboard/components/DashboardSideNav.tsx` |
| Theme | `apps/cloud/frontend/src/theme/cloudTheme.ts` |