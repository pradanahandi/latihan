# AGENTS.md

## Project Overview

OpenClaude is a CLI tool that brings Claude Code capabilities to any LLM provider (OpenAI, Gemini, DeepSeek, Ollama, and 200+ models). The main source is in `openclaude/` with TypeScript under `openclaude/src/`.

## Build Commands

```bash
# Build
bun run build

# Development (build + run)
bun run dev

# Type checking
npm run typecheck

# Smoke test (build + verify)
npm run smoke

# Hardening checks
npm run hardening:check       # smoke + runtime doctor
npm run hardening:strict      # typecheck + hardening:check
```

## Testing

Tests use **Bun test** framework. Tests are co-located with source files using `.test.ts` suffix.

```bash
# Run all tests
bun test

# Run specific test file
bun test src/utils/providerRecommendation.test.ts

# Run specific test by name
bun test --test-name-pattern="coding goal"

# Run multiple test files
bun test src/services/api/*.test.ts src/utils/context.test.ts

# Provider recommendation tests
npm run test:provider-recommendation

# Provider tests
npm run test:provider
```

## Code Style Guidelines

### TypeScript Configuration
- Target: ES2022, Module: ESNext, ModuleResolution: bundler
- Strict mode enabled
- Path alias: `src/*` maps to `./src/*`

### Imports
- **Always use `.js` extension** for local imports (ESM requirement)
  ```typescript
  // Correct
  import { getOauthConfig } from '../constants/oauth.js'
  import { jsonParse } from '../utils/slowOperations.js'
  
  // Wrong
  import { getOauthConfig } from '../constants/oauth'
  ```
- Group imports: external packages → path aliases → relative imports
- Use `import type` for type-only imports
  ```typescript
  import type { SessionHandle, SessionSpawnOpts } from './types.js'
  ```

### Naming Conventions
- **Files**: kebab-case (`provider-recommendation.ts`, `session-runner.ts`)
- **Functions/Variables**: camelCase (`getBridgeAccessToken`, `safeFilenameId`)
- **Types/Interfaces/Classes**: PascalCase (`SessionHandle`, `PermissionRequest`)
- **Constants**: SCREAMING_SNAKE_CASE for magic values, camelCase for exported const objects
  ```typescript
  const MAX_ACTIVITIES = 10
  const CHILD_ENV_ALLOWLIST = new Set([...])
  ```

### Error Handling
- Use error IDs from `src/constants/errorIds.ts` for production tracking
- Increment the `Next ID` counter when adding new errors
- Use try-catch with specific error types when possible
- Prefer `jsonParse` over `JSON.parse` for consistent error handling

### Type Patterns
- Use Zod for runtime validation of external data
- Generic types for reusable components:
  ```typescript
  type PermissionDecision<Input extends { [key: string]: unknown } = { [key: string]: unknown }>
  ```
- Discriminated unions for state machines:
  ```typescript
  type PermissionUpdate =
    | { type: 'addRules'; destination: PermissionUpdateDestination; rules: PermissionRuleValue[] }
    | { type: 'setMode'; destination: PermissionUpdateDestination; mode: ExternalPermissionMode }
  ```

### JSDoc Comments
- Use JSDoc for complex functions and public APIs
- Document parameters, return values, and side effects
- Include context for non-obvious behavior

### Testing Patterns
- Use `node:assert/strict` for assertions with `node:test` (or `bun:test`)
- Helper factories for test data:
  ```typescript
  function model(name: string, overrides = {}): OllamaModelDescriptor {
    return { name, sizeBytes: null, family: null, ...overrides }
  }
  ```
- Save/restore environment variables between tests:
  ```typescript
  const originalEnv = { ...process.env }
  afterEach(() => { Object.assign(process.env, originalEnv) })
  ```
- Export internal functions for testing with `_nameForTesting` pattern

### Console Usage
- Use `// biome-ignore lint/suspicious/noConsole:: intentional` when console output is required (SDK loggers, etc.)

### React Components
- Use React 19 with `react-jsx` JSX transform
- Use `react-compiler-runtime` for compiler optimizations

## Directory Structure

```
openclaude/
├── src/
│   ├── bridge/          # Bridge functionality
│   ├── commands/        # CLI commands
│   ├── constants/       # Constants and enums
│   ├── skills/          # MCP skills
│   ├── services/        # API clients, OAuth, analytics
│   ├── tasks/           # Task management
│   ├── types/           # Type definitions
│   ├── utils/           # Utility functions
│   ├── vim/             # Vim mode
│   └── ink/             # Terminal UI
├── scripts/             # Build and utility scripts
└── bin/                 # CLI entry point
```

## Common Dev Commands

```bash
# Start with specific provider
bun run dev:ollama       # Local Ollama
bun run dev:openai       # OpenAI
bun run dev:gemini        # Google Gemini
bun run dev:codex         # GitHub Copilot

# Quick profiles
bun run profile:fast      # Fast local model
bun run profile:code      # Coding model
```
