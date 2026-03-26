import Database from 'better-sqlite3';
import { logger } from '../lib/logger.js';

const DB_PATH = process.env.DB_PATH ?? './data/app.db';

export const db = new Database(DB_PATH);

db.pragma('journal_mode = WAL');
db.pragma('foreign_keys = ON');

logger.info({ path: DB_PATH }, 'Database opened');
