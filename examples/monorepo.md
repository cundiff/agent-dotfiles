# Example: Large Monorepo

How to use agent-dotfiles when working in a monorepo managed by Turborepo, Nx, or pnpm workspaces.

## Context

Large monorepos typically have:
- 10–200+ packages under `packages/`, `apps/`, or `libs/`
- A workspace manager (pnpm, Yarn, npm workspaces)
- A build orchestrator (Turborepo, Nx, Bazel, Rush)
- Shared config packages (eslint-config, tsconfig, tailwind-preset)
- Internal package dependencies that form a dependency graph

## Which features matter most

### Rules

**repo-discovery.mdc** is the most important rule. Without it, the agent will treat the repo as a single project and make mistakes like:
- Editing a shared utility without checking which packages consume it
- Running tests at the root instead of for the affected package
- Installing dependencies in the wrong package

**planning-first.mdc** prevents the agent from making cross-package changes without understanding the dependency graph first.

**safe-refactors.mdc** enforces incremental changes, which is critical when a shared package is consumed by 50 other packages.

### Skills

**repo-onboarding** should produce output like:

```
## Project: acme-platform
Type: TypeScript / Next.js + Express / monorepo (pnpm workspaces + Turborepo)

### Packages (14)
apps/
  web/           — Next.js frontend (main product)
  admin/         — Next.js admin dashboard
  docs/          — Docusaurus documentation site

packages/
  ui/            — Shared React component library
  api-client/    — Generated API client (OpenAPI)
  config-eslint/ — Shared ESLint config
  config-ts/     — Shared tsconfig bases
  db/            — Prisma schema and client
  auth/          — Authentication utilities
  logger/        — Structured logging
  utils/         — Shared helpers
  types/         — Shared TypeScript types
  email/         — Email templates (React Email)

### Dependency graph (simplified)
web → ui, api-client, auth, types
admin → ui, api-client, auth, types
ui → types (standalone, no app dependencies)
api-client → types
db → types
auth → db, types
```

### Agents

**repo-cartographer** is valuable for initial orientation. In a monorepo with 100+ packages, the agent can map the dependency graph and identify:
- Core packages (depended on by many)
- Leaf packages (no downstream dependents — safer to modify)
- Circular dependencies (problems to flag)

**verifier** is important after cross-package changes. It should:
- Run tests for all affected packages, not just the one that was edited
- Check that the Turborepo/Nx task graph completes without errors
- Verify that no package has a broken import

## Example prompts

### Scoped change in a shared package

```
/make-plan

Task: Add a `useMediaQuery` hook to the shared `packages/ui` library.
```

The plan should identify:
- Only `packages/ui` needs modification
- Tests should be added in `packages/ui`
- No downstream packages need changes (it's an addition, not a modification)
- The hook should follow the existing pattern in `packages/ui/src/hooks/`

### Cross-package refactor

```
/make-plan

Task: Rename the `ApiError` class in `packages/api-client` to `HttpError`.
```

The plan should identify:
- `packages/api-client` — rename the class definition and update exports
- Every package that imports `ApiError` needs updating (search for all references)
- Check for string references in error handling, logging, and tests
- Order: update the definition → update each consumer → run full test suite

### Verifying after changes

```
Delegate to the verifier agent to check my last set of changes.
The change was scoped to packages/ui and packages/web.
```

The verifier should:
- Run `turbo run test --filter=ui --filter=web` (or equivalent)
- Check for lint errors in both packages
- Confirm no imports were broken in other packages that depend on `ui`

## Common pitfalls

1. **Root-level operations** — Don't run `npm install` at the root expecting it to affect a specific package. Use `pnpm --filter=ui add lodash` or equivalent.
2. **Implicit dependencies** — Packages may depend on each other through transitive imports. The agent should check the workspace dependency graph, not just direct imports.
3. **Build order** — Shared packages may need to be built before consumers can use them. The agent should understand the Turborepo/Nx task pipeline.
4. **Config inheritance** — ESLint and TypeScript configs often extend shared configs from internal packages. Editing the shared config affects all consumers.
