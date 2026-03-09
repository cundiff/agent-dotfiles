# Example: Design System Repo

How to use agent-dotfiles when working in a component library or design system.

## Context

Design system repos typically include:
- A token layer (colors, spacing, typography, elevation) defined in JSON, CSS variables, or a theme object
- A component library (30–200+ components) with a consistent API surface
- Documentation (Storybook, Docusaurus, custom docs site)
- Accessibility requirements baked into every component
- Downstream consumers across multiple products

## Which features matter most

### Rules

**repo-discovery.mdc** is critical. Design system repos have non-obvious structure — the agent needs to find:
- Where tokens are defined (e.g. `tokens/`, `theme/`, `src/styles/`)
- How components are organized (flat, grouped by domain, atomic design levels)
- The component export pattern (barrel files, individual package exports)

**safe-refactors.mdc** matters because components have public APIs consumed by downstream products. A prop rename or behavior change in a shared `Button` component can break dozens of consumers.

### Skills

**design-system-analysis** is the primary skill. It helps the agent:
- Identify the token source of truth and consumption pattern
- Audit component API consistency across the library
- Flag hardcoded values that should reference tokens
- Check accessibility attributes

**safe-refactor** is essential. Changes to shared components have a wide blast radius. The agent should map all internal consumers before modifying any component API.

### Agents

**design-system-reviewer** is the most useful subagent. It checks:
- Token usage: design tokens instead of hardcoded hex colors, pixel values, or font sizes
- API consistency: same prop names and patterns across component families (e.g. `size`, `variant`, `disabled` conventions)
- Accessibility: keyboard navigation, ARIA attributes, focus management, color contrast
- Composition patterns: consistent use of the repo's chosen model (compound components, slots, render props)

## Example prompts

### Onboarding

```
/onboard-repo
```

Expected output highlights the token layer, component inventory, documentation setup, and test framework.

### Adding a new component

```
/make-plan

Task: Add a new Badge component that renders a small label
with color variants (info, success, warning, error) using
the existing token system.
```

The plan should reference:
- Where to place the component based on existing organization patterns
- Which tokens to use for each color variant
- Props to support, following existing API conventions in the library
- Accessibility: appropriate role, contrast requirements
- Tests and Storybook stories

### Reviewing changes

```
/review-diff
```

The review should check for:
- Hardcoded color or spacing values (should reference tokens)
- Missing or inconsistent prop names vs sibling components
- Missing `aria-label`, `role`, or keyboard interaction support
- Whether the component follows the repo's composition model

## Configuration tips

- The `demo-mode.mdc` rule is useful when onboarding new contributors. It makes the agent explain design system conventions as it works.
- Consider adding a project-specific rule (e.g. `design-tokens.mdc`) that lists your actual token file paths and naming conventions. This makes the agent's token checks more precise.
- If your system uses a specific prop convention (e.g. `isDisabled` vs `disabled`), add that to a custom rule so the agent enforces it automatically.
