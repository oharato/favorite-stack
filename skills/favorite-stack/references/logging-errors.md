# Logging & Error Handling Reference

## Pino Logger Setup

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

## Usage Patterns

Always pass a context object as the first argument. This keeps logs structured and searchable.

```typescript
// ✅ Structured — context object first, message second
logger.info({ userId, action: 'login' }, 'User logged in');
logger.warn({ requestId, duration: 1200 }, 'Slow request');
logger.error({ err, userId }, 'Payment failed');

// ❌ Unstructured — hard to query or alert on
logger.info(`User ${userId} logged in`);
```

### Log Levels

| Level | Use for |
|---|---|
| `trace` | Fine-grained debugging (disabled by default) |
| `debug` | Development diagnostics |
| `info` | Normal operations (default) |
| `warn` | Unexpected but handled situations |
| `error` | Errors that were caught and handled |
| `fatal` | Unrecoverable errors — app should shut down |

### Child Loggers (Request-Scoped Context)

Create a child logger per request to automatically include shared context.

```typescript
// In a request handler / middleware
const reqLogger = logger.child({ requestId: req.id, path: req.url });

reqLogger.info('Request received');
reqLogger.info({ userId }, 'User authenticated');
// Both logs will include requestId and path automatically
```

### Error Logging

Pass the error as `err` in the context object — Pino serializes it properly.

```typescript
try {
  await processPayment(order);
} catch (err) {
  logger.error({ err, orderId: order.id }, 'Payment processing failed');
  // Re-throw or return error response
}
```

Log errors **at the boundary** (where you catch and handle them), not at the throw site.

---

## Error Classes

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

export class ValidationError extends AppError {
  constructor(message: string) {
    super(message, 'VALIDATION_ERROR', 400);
  }
}
```

### Usage

```typescript
import { NotFoundError, ValidationError } from '../lib/errors.js';

// Throw typed errors — not generic Error
const user = getUserById.get(id);
if (!user) throw new NotFoundError('User', id);

if (!email.includes('@')) throw new ValidationError('Invalid email address');
```

### Error Boundary Pattern

Catch and log at the outermost handler. Don't log the same error multiple times.

```typescript
// In your route/request handler
try {
  const result = await handleRequest(req);
  res.json(result);
} catch (err) {
  if (err instanceof AppError) {
    logger.warn({ err, path: req.url }, err.message);
    res.status(err.statusCode).json({ error: err.code, message: err.message });
  } else {
    logger.error({ err, path: req.url }, 'Unhandled error');
    res.status(500).json({ error: 'INTERNAL_ERROR' });
  }
}
```
