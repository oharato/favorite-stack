# TypeScript & Tooling Reference

## Compiler: tsgo (not tsc)

`@typescript/native-preview` is the Go-based TypeScript compiler. Use it for type checking — it's faster and is the future of the toolchain.

```bash
tsgo --noEmit   # ✅ correct
tsc --noEmit    # ❌ wrong compiler for this project
```

## tsconfig.json

```json
{
  "compilerOptions": {
    "target": "ES2024",
    "module": "ESNext",
    "moduleResolution": "bundler",
    "verbatimModuleSyntax": true,
    "strict": true,
    "noEmit": true,
    "esModuleInterop": true,
    "skipLibCheck": true,
    "resolveJsonModule": true
  }
}
```

`verbatimModuleSyntax: true` — the compiler errors if you write a type-only import without the `type` keyword. This is intentional.

## Key Patterns

### Type-only imports

```typescript
import type { User } from './types.js';         // ✅
import { type User } from './types.js';         // ✅ inline syntax
import { User } from './types.js';              // ❌ will error with verbatimModuleSyntax
```

### `satisfies` operator

Narrows a value to a specific type without widening it. Prefer over type assertions.

```typescript
const config = {
  port: 3000,
  host: 'localhost',
} satisfies ServerConfig;

config.port   // type: number (not ServerConfig['port'])
```

### `unknown` over `any`

```typescript
function parse(raw: unknown): User {
  if (!isUser(raw)) throw new ValidationError('invalid user shape');
  return raw;  // narrowed to User
}
```

### `using` keyword (Node 24, resource cleanup)

```typescript
function processFile(path: string) {
  using handle = openFile(path);  // [Symbol.dispose] called automatically on scope exit
  return handle.read();
}
// No try/finally needed — handle is closed even if an error is thrown
```

To make your own disposable:
```typescript
class DbTransaction {
  [Symbol.dispose]() { this.rollbackIfPending(); }
}
```

### `.js` extensions in imports

Required because this project uses ESM (`"type": "module"` in package.json). The TypeScript compiler resolves `.ts` → `.js` at type-check time, but the runtime needs `.js`.

```typescript
import { logger } from './lib/logger.js';    // ✅ runtime-safe
import { logger } from './lib/logger';       // ❌ breaks at runtime
import { logger } from './lib/logger.ts';    // ❌ invalid ESM
```

## Linting & Formatting

```bash
pnpm lint    # oxlint src/ — catches no-console, no-var, prefer-const, etc.
pnpm fmt     # oxfmt src/ — formats code
pnpm check   # runs lint + fmt + typecheck together
```

Run `pnpm check` before every commit. CI will fail on lint errors.

