---
name: design-system-analysis
description: Analyze a design system or component library to understand its tokens, component APIs, and usage patterns. Use when working with design systems, component libraries, or theming, or when user asks about component consistency, token usage, or design compliance.
---

# Design System Analysis

## When to activate

- Working in a repo that contains or consumes a design system
- User mentions design tokens, component APIs, theming, or visual consistency
- Modifying UI components and need to understand existing patterns

## Steps

### 1. Identify the design system

Look for signals:
- **Token files**: `tokens.json`, `variables.css`, `theme.ts`, design token directories
- **Component library**: Check dependencies for known design system packages (`@mui/material`, `@radix-ui/*`, `@chakra-ui/*`, etc.) or internal component packages
- **Theme config**: Tailwind config (`tailwind.config`), styled-components theme, CSS custom property definitions
- **Storybook**: `.storybook/` directory indicates a component catalog

### 2. Map the token layer

Catalog the token categories in use:
- **Color**: Primitives (blue-500) vs semantic (color-accent, color-danger)
- **Spacing**: Scale system (4px grid, 8px grid, t-shirt sizes)
- **Typography**: Font families, size scale, weight tokens
- **Elevation/shadow**: Layer system
- **Breakpoints**: Responsive boundaries

Note the source of truth (CSS variables, JS theme object, design token JSON) and the consumption pattern (direct reference, utility classes, theme provider).

### 3. Audit component API patterns

Sample 5-10 components and check for:
- **Prop naming consistency**: `size` vs `sz`, `variant` vs `type`, `disabled` vs `isDisabled`
- **Composition model**: Compound components, render props, slots, children-based
- **Event handling**: `onChange` vs `onValueChange`, callback signatures
- **Ref forwarding**: Are refs forwarded consistently?
- **Default values**: Are defaults sensible and documented?

### 4. Check accessibility baseline

For sampled components, verify:
- Semantic HTML elements (button, nav, dialog — not div for everything)
- ARIA attributes where needed (aria-label, aria-expanded, role)
- Keyboard navigation support
- Focus management in modals/dialogs
- Color contrast (check if enforced via tokens)

### 5. Identify anti-patterns

Flag:
- Hardcoded color/spacing values that should use tokens
- Inconsistent component APIs across the library
- Missing accessibility attributes
- Duplicated components with overlapping functionality
- Tokens defined but not used

### 6. Produce analysis

Output a structured report:

```markdown
## Design System: [name]
**Token source**: [file/package]
**Component count**: [n]
**Consumption pattern**: [CSS vars | theme object | utility classes]

### Token coverage
- Colors: [complete | partial | missing]
- Spacing: [complete | partial | missing]
- Typography: [complete | partial | missing]

### Component API consistency
- [finding 1]
- [finding 2]

### Issues found
- [severity] [description]

### Recommendations
- [actionable suggestion 1]
- [actionable suggestion 2]
```
