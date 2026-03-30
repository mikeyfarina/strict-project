# strict-project

Reference TypeScript scaffolding with the strictest possible configuration. Use this as a starting point for new TypeScript projects that demand maximum type safety and code quality.

## What's Included

- **TypeScript 6.0** -- every strict compiler option enabled
- **Biome 2.4** -- all 8 rule categories set to `error`
- **Lefthook** -- git hooks for pre-commit and pre-push validation
- **Knip** -- dead code and unused export detection
- **Gitleaks** -- secret scanning in git hooks and CI
- **GitHub Actions** -- CI workflow running all checks on PRs
- **EditorConfig** -- consistent editor formatting
- **Claude Code hooks** -- automated lint checking and pre-commit gates

## Quick Start

```bash
# Clone
git clone https://github.com/mikeyfarina/strict-project.git my-project
cd my-project

# Install with your preferred package manager
npm install    # or: pnpm install / yarn install / bun install

# Install gitleaks (required for git hooks)
brew install gitleaks  # macOS
# See https://github.com/gitleaks/gitleaks for other platforms

# Verify everything works
npm run validate
```

## Package Manager Agnostic

This project works with npm, pnpm, yarn, and bun. No lockfile is committed. After cloning, install dependencies with your preferred tool and commit your lockfile.

## Gitleaks

Gitleaks is a Go binary, not an npm package. Install it separately:

- **macOS**: `brew install gitleaks`
- **Linux**: Download from [GitHub releases](https://github.com/gitleaks/gitleaks/releases)
- **CI**: Uses the official `gitleaks/gitleaks-action@v2` GitHub Action

If gitleaks is not installed, the git hook secret scanning step will be skipped with a warning.

## Customizing for Your Project

1. Update `tsconfig.json` `include` array for your source layout
2. Add framework Biome domains (`react`, `next`, `vue`, etc.) to `biome.json`
3. Add runtime types to `tsconfig.json` (e.g., `"types": ["@types/node"]`)
4. Update `knip.json` entry/project patterns
5. Uncomment your lockfile in `.gitignore`
6. Update this README

## License

MIT
