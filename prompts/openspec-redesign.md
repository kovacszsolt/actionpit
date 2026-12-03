/openspec-propose Create the change "redesign-ui".

Goal: Redesign the existing application's UI based on the design package in docs/design/. This is a visual/UX change only — existing behavior, business logic, API and data model must stay unchanged.

Inputs (read in this order):
1. docs/design/DESIGN-HANDOFF.md – primary source: intent, screens, interaction notes
2. docs/design/styles/tokens.css – source of truth for design tokens (CSS variables)
3. docs/design/DESIGN-TOKENS.md – documentation and usage rules for the tokens
4. docs/design/DESIGN-MANIFEST.json – list of screens/components and their mapping
5. docs/design/components.html and docs/design/styles/app.css – component reference
6. docs/design/index.html and docs/design/app.js – visual prototype ONLY

Rules:
- Treat index.html and app.js as a visual reference. Do not copy their JavaScript logic or mock data into the app.
- First analyze the current codebase and map every existing screen/component to its counterpart in the design. List gaps: screens in the design that have no implementation, and existing screens the design does not cover.
- Adopt docs/design/styles/tokens.css as the single source of truth for tokens: bring it into the app's style system (as-is if the stack uses plain CSS, or mapped to the theme config if it uses e.g. Tailwind or a CSS-in-JS theme). If tokens.css and DESIGN-TOKENS.md disagree, list it under Open questions.
- Use docs/design/styles/app.css as a reference for component styling, not as a file to copy wholesale. Port only the styles the app's components actually need, restructured to fit the app's existing styling approach. No unused prototype CSS.
- No hard-coded colors, font sizes, spacing or radii anywhere — always reference tokens.
- Keep all existing specs' functional requirements valid (slot calculation, double-booking prevention, Europe/Budapest timezone). Existing tests must keep passing.
- Write UI requirements as given/when/then scenarios (including empty, loading, error and validation states, and responsive behavior).
- Include "Assumptions", "Out of scope" and "Open questions" sections. Where the design conflicts with current behavior, list it under Open questions instead of deciding silently.
- tasks.md: at most 6 phases, each ending in a runnable state. Suggested order: tokens/base styles → layout/navigation → shared components → screens one by one → states & responsive → visual QA against the design.

Do not write application code yet.