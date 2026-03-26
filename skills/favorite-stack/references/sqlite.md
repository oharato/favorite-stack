# SQLite Reference

## Connection Setup

Always configure these two pragmas immediately after opening the database. WAL mode improves concurrent read performance; foreign keys are disabled by default in SQLite.

```typescript
// src/db/index.ts
import Database from 'better-sqlite3';

const db = new Database(process.env.DB_PATH ?? './data/app.db');
db.pragma('journal_mode = WAL');   // better concurrent reads
db.pragma('foreign_keys = ON');    // enforce FK constraints (off by default!)

export { db };
```

## Prepared Statements

Always use prepared statements. Never interpolate user input into SQL strings.

```typescript
// ✅ Correct — typed and safe
const getUserById = db.prepare<[number], User>(
  'SELECT * FROM users WHERE id = ?'
);
const user = getUserById.get(userId);        // User | null

const listUsers = db.prepare<[], User>('SELECT * FROM users');
const users = listUsers.all();               // User[]

const insertUser = db.prepare<[string, string], User>(
  'INSERT INTO users (name, email) VALUES (?, ?) RETURNING *'
);
const newUser = insertUser.get(name, email) as User;

// ❌ Never do this
db.prepare(`SELECT * FROM users WHERE id = ${userId}`).get();
```

## Transactions

Wrap multi-step writes in a transaction to ensure atomicity.

```typescript
const transfer = db.transaction((fromId: number, toId: number, amount: number) => {
  debit.run(amount, fromId);
  credit.run(amount, toId);
  insertLog.run(fromId, toId, amount);
});

transfer(1, 2, 100);  // all three statements commit together or all roll back
```

## Migrations

Use sequential numbered SQL files. Run them in order on startup.

```
src/db/migrations/
├── 001_init.sql
├── 002_add_users.sql
└── 003_add_sessions.sql
```

```typescript
// src/db/migrations/001_init.sql
CREATE TABLE IF NOT EXISTS users (
  id    INTEGER PRIMARY KEY AUTOINCREMENT,
  name  TEXT    NOT NULL,
  email TEXT    NOT NULL UNIQUE,
  created_at INTEGER NOT NULL DEFAULT (unixepoch())
);
```

Simple migration runner:

```typescript
import { readdir, readFile } from 'node:fs/promises';
import { join } from 'node:path';
import { db } from './index.js';

export async function runMigrations(dir: string) {
  db.exec(`CREATE TABLE IF NOT EXISTS _migrations (name TEXT PRIMARY KEY)`);
  const applied = new Set(
    db.prepare<[], { name: string }>('SELECT name FROM _migrations').all().map(r => r.name)
  );

  const files = (await readdir(dir)).filter(f => f.endsWith('.sql')).sort();
  for (const file of files) {
    if (applied.has(file)) continue;
    const sql = await readFile(join(dir, file), 'utf8');
    db.transaction(() => {
      db.exec(sql);
      db.prepare('INSERT INTO _migrations VALUES (?)').run(file);
    })();
  }
}
```

## Type Helpers

Define row types close to the table definition:

```typescript
// src/db/types.ts
export interface UserRow {
  id: number;
  name: string;
  email: string;
  created_at: number;
}
```
