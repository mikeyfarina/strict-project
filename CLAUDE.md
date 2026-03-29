# CLAUDE.md

This file provides guidance to Claude Code when working in this repository.

## What This Repo Is

A reference scaffolding repository demonstrating the strictest possible TypeScript and Biome configuration. Config files only -- no application source code.

## Commands

```bash
# Lint + format check (no auto-fix)
biome check .

# Lint + format with auto-fix
biome check --write .

# TypeScript type checking
tsc --noEmit

# Dead code / unused export detection
knip

# Run all checks (CI equivalent)
biome ci . && tsc --noEmit && knip
```

## TypeScript Rules

- `strict: true` plus every additional strict option enabled
- Never use `as any`, `@ts-ignore`, or `biome-ignore`
- `@ts-expect-error` is allowed only in test files
- Prefer `unknown` over `any`; use type narrowing

## Formatting

- 2-space indentation (spaces, not tabs)
- Single quotes in JS/TS
- Semicolons always
- Trailing commas in all positions
- Line width: 100

## Configuration Files

| File | Purpose |
|------|---------|
| `tsconfig.json` | TypeScript compiler -- every strict option enabled |
| `biome.json` | Linting + formatting -- all rule categories as error |
| `lefthook.yml` | Git hooks -- pre-commit and pre-push checks |
| `knip.json` | Dead code detection |
| `.editorconfig` | Editor formatting defaults |
| `.claude/settings.json` | Claude Code hooks and permissions |
| `.github/workflows/ci.yml` | GitHub Actions CI pipeline |

## Slash Commands

| Command | Purpose |
|---------|---------|
| `/review` | Smart pre-commit review — detective analysis then targeted agent checks |

## Evolving the Review Command

As the codebase grows and new technologies/frameworks are added, the `/review` command should grow with it. When introducing a new domain (e.g., React, a database ORM, a CMS, analytics, SEO), add a corresponding detective signal section and agent prompt template to `.claude/commands/review.md`. The review command should always reflect the full surface area of the project.

## Customization

When using this as a starting point:
1. Update `tsconfig.json` `include` to match your source layout
2. Add framework-specific Biome domains in `biome.json` (react, next, vue, etc.)
3. Add runtime type packages to tsconfig `types` if needed (e.g., `@types/node`)
4. Uncomment your lockfile in `.gitignore`
5. Update `knip.json` entry/project patterns
