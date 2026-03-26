# Favorite Stack – AI Agent Instructions

This file is the **single source of truth** for all AI coding assistants.
Platform-specific files (`CLAUDE.md`, `GEMINI.md`, `.github/copilot-instructions.md`) are synced from here via `scripts/sync-ai-instructions.sh`.

---

## Tech Stack

| Category        | Tool                             | Notes                              |
| --------------- | -------------------------------- | ---------------------------------- |
| Runtime         | Node.js 24                       | Use native ESM, `using` keyword    |
| Language        | TypeScript (`@typescript/native-preview`) | Type-check with `tsgo`, not `tsc` |
| Package Manager | pnpm                             | Always use pnpm, never npm/yarn    |
| Bundler         | Vite                             | Target `es2024`                    |
| Testing         | Vitest                           | Co-locate `*.test.ts` with source  |
| Database        | SQLite (`better-sqlite3`)        | WAL mode, prepared statements      |
| Frontend        | Alpine.js v3                     | Minimal JS sprinkles               |
| CSS             | Pico.css v2                      | Semantic HTML first                |
| Logging         | Pino                             | Structured JSON, never console.log |
| Linter          | oxlint                           | Run `pnpm lint`                    |
| Formatter       | oxfmt                            | Run `pnpm fmt`                     |

---

## Commands

```bash
pnpm install          # Install dependencies
pnpm dev              # Start dev server (Vite)
pnpm build            # Build for production
pnpm preview          # Preview production build

pnpm test             # Run tests (Vitest, single run)
pnpm test:watch       # Run tests in watch mode
pnpm test:coverage    # Run tests with coverage

pnpm lint             # oxlint src/
pnpm fmt              # oxfmt src/
pnpm typecheck        # tsgo --noEmit
pnpm check            # lint + fmt + typecheck (all at once)
```

---

## Project Structure

```
favorite-stack/
├── AGENTS.md               # AI instructions (this file)
├── package.json
├── tsconfig.json
├── vite.config.ts
├── vitest.config.ts
├── .oxlintrc.json
├── .env                    # Local env (never commit)
├── .env.example            # Env template (commit this)
├── public/
│   └── index.html          # HTML entry point
└── src/
    ├── main.ts             # App entry point (imported by index.html)
    ├── app.ts              # App setup / route mounting
    ├── db/
    │   ├── index.ts        # SQLite connection & migration runner
    │   └── migrations/     # *.sql migration files (001_init.sql, etc.)
    ├── routes/             # Route handlers (one file per resource)
    ├── middleware/         # Request middleware
    └── lib/
        ├── logger.ts       # Pino logger singleton
        └── errors.ts       # Typed error classes
```

---

## TypeScript

- **Always use `tsgo`** (`@typescript/native-preview`) — never `tsc`
- `tsconfig.json` uses `"moduleResolution": "bundler"` and `"module": "ESNext"`
- Target `ES2024` — Node 24 and modern browsers support it natively
- Use `import type` for type-only imports
- Use `satisfies` for narrowing without widening
- Prefer `unknown` over `any`; narrow types explicitly

```typescript
// ✅ Good
import type { User } from './types.js';
const config = { port: 3000 } satisfies Config;

// ❌ Bad
import { User } from './types.js';   // missing `type` keyword
const config: any = { port: 3000 };
```

### Resource Cleanup (Node 24)

Use the `using` keyword for disposable resources:

```typescript
function withDb() {
  using db = openDatabase();  // auto-closes on scope exit
  return db.query('SELECT 1');
}
```

---

## Code Style

- **Formatter**: `oxfmt` — always run before committing
- **Linter**: `oxlint` — fix all errors/warnings
- Never `var` — always `const` / `let`
- Never `console.log` — use Pino logger
- ES modules only: `import`/`export`, never `require`/`module.exports`

---

## SQLite Patterns

```typescript
// src/db/index.ts
import Database from 'better-sqlite3';
import { logger } from '../lib/logger.js';

const db = new Database(process.env.DB_PATH ?? './data/app.db');

db.pragma('journal_mode = WAL');   // better concurrent read performance
db.pragma('foreign_keys = ON');    // enforce FK constraints

export { db };
```

```typescript
// Prepared statements — always use these, never string interpolation
const getUserById = db.prepare<[number], User>(
  'SELECT * FROM users WHERE id = ?'
);
const user = getUserById.get(userId);  // null if not found

const insertUser = db.prepare(
  'INSERT INTO users (name, email) VALUES (?, ?) RETURNING *'
);
const newUser = insertUser.get(name, email) as User;
```

---

## Alpine.js Patterns

```html
<!-- State with x-data -->
<div x-data="{ count: 0 }">
  <button @click="count++">+</button>
  <span x-text="count"></span>
</div>

<!-- Async initialization with x-init -->
<div x-data="{ items: [] }" x-init="items = await fetch('/api/items').then(r => r.json())">
  <template x-for="item in items" :key="item.id">
    <li x-text="item.name"></li>
  </template>
</div>

<!-- Component extraction -->
<div x-data="myComponent()">...</div>
<script>
  function myComponent() {
    return {
      open: false,
      toggle() { this.open = !this.open; },
    };
  }
</script>
```

---

## Pico.css Conventions

- Use **semantic HTML5** — `<main>`, `<article>`, `<section>`, `<nav>`, `<header>`, `<footer>`
- Pico styles these elements automatically — avoid wrapping in unnecessary `<div>`s
- For buttons: use `<button>` or `<a role="button">`, never `<div>`
- Use `<article>` for card-style components
- Theming via CSS custom properties (`--pico-color-*`, `--pico-font-size-*`)

```html
<!-- Card pattern -->
<article>
  <header>Card Title</header>
  <p>Card content</p>
  <footer>
    <a href="#" role="button">Action</a>
  </footer>
</article>

<!-- Form pattern (Pico styles fieldsets and inputs automatically) -->
<form>
  <fieldset>
    <label>
      Name
      <input type="text" name="name" placeholder="Your name" />
    </label>
  </fieldset>
  <button type="submit">Submit</button>
</form>
```

---

## Pino Logger

```typescript
// src/lib/logger.ts
import pino from 'pino';

export const logger = pino({
  level: process.env.LOG_LEVEL ?? 'info',
  ...(process.env.NODE_ENV !== 'production' && {
    transport: {
      target: 'pino-pretty',
      options: { colorize: true },
    },
  }),
});
```

```typescript
// Usage — always pass context as first argument
logger.info({ userId, action: 'login' }, 'User logged in');
logger.warn({ requestId, path }, 'Slow request detected');
logger.error({ err, userId }, 'Failed to process payment');

// Child logger for scoped context
const requestLogger = logger.child({ requestId: req.id });
requestLogger.info('Handling request');
```

---

## Vitest Testing

```typescript
// src/routes/users.test.ts
import { describe, it, expect, beforeEach, afterEach } from 'vitest';

describe('users route', () => {
  beforeEach(() => {
    // Setup test DB state
  });

  afterEach(() => {
    // Cleanup
  });

  it('returns a user by id', async () => {
    const result = getUserById(1);
    expect(result).toMatchObject({ id: 1, name: expect.any(String) });
  });
});
```

- Test files: `src/**/*.test.ts` (co-located with source)
- Use `vitest.config.ts` for configuration
- Prefer `vi.spyOn` over `vi.mock` when possible
- Use in-memory SQLite (`:memory:`) for DB tests

---

## Error Handling

```typescript
// src/lib/errors.ts
export class AppError extends Error {
  constructor(
    message: string,
    public readonly code: string,
    public readonly statusCode = 500,
  ) {
    super(message);
    this.name = 'AppError';
  }
}

export class NotFoundError extends AppError {
  constructor(resource: string, id: string | number) {
    super(`${resource} not found: ${id}`, 'NOT_FOUND', 404);
  }
}
```

- Log errors **at the boundary** where they're caught, not where they're thrown
- Use typed error classes, not generic `Error`
- Never swallow errors silently

---

## Environment Variables

```bash
# .env.example
NODE_ENV=development
LOG_LEVEL=debug
DB_PATH=./data/app.db
PORT=3000
```

- Copy `.env.example` → `.env` and fill in real values
- Access with explicit fallbacks: `process.env.PORT ?? '3000'`
- Never commit `.env`

---

## Do's and Don'ts

| ✅ Do | ❌ Don't |
|---|---|
| `import type` for type-only imports | `import` without `type` for types |
| `const` / `let` | `var` |
| `logger.info(...)` (Pino) | `console.log(...)` |
| `unknown` + type narrowing | `any` |
| Prepared statements for SQL | String-interpolated SQL |
| Semantic HTML with Pico | `<div>` soup |
| `tsgo --noEmit` for type checking | `tsc` |
| `pnpm` | `npm` / `yarn` |
| ES module imports (`import`) | CommonJS (`require`) |
| `.js` extension in imports | Extensionless imports |
