You are building an application with Open Design. Follow the design system strictly.

## Application
{{ALKALMAZÁS_LEÍRÁSA — mit csinál, kinek szól, fő funkciók, 3–6 kulcs képernyő}}

Platform: {{web / mobile / desktop}}
UI language: {{magyar / angol}}

## Design system
- Use the DESIGN.md in this repo if it exists. It is the single source of truth.
- If there is no DESIGN.md, fork the reference system "{{DESIGN_SYSTEM — pl. Linear, Ant, Cal.com}}"
  and write it to DESIGN.md before building anything.
- Brand overrides on top of the base system:
  - Primary color: {{#HEX vagy "keep base"}}
  - Accent color: {{#HEX vagy "keep base"}}
  - Font: {{font neve vagy "keep base"}}
- Colors must come only from the palette tokens in DESIGN.md. Never use hard-coded or
  ad-hoc colors. Use semantic tokens (primary, surface, text, border, success, warning,
  danger) instead of raw values.
- Support light and dark mode from the same tokens.

## Rules
- Spacing, radius, typography scale and motion all come from DESIGN.md tokens.
- Use consistent components across all screens (buttons, inputs, cards, tables,
  modals, navigation). Don't create one-off variants.
- Accessibility: WCAG AA contrast, visible focus states, keyboard navigation,
  labels on every form field.
- Responsive layout: mobile first, with breakpoints from the system.
- Every data view needs empty, loading and error states.
- Use realistic sample data, not lorem ipsum.

## Output
1. Confirm which design system and overrides you applied (2–3 lines).
2. List the screens you will build.
3. Build the screens.
4. If you had to add a new token or component, add it to DESIGN.md and say so.