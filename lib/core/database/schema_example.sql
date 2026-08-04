-- Example table schema with proper date storage
-- All dates are stored as UTC DateTime in ISO8601 format

CREATE TABLE expenses (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  title TEXT NOT NULL,
  amount REAL NOT NULL,
  category TEXT NOT NULL,
  account_id INTEGER NOT NULL,
  -- Store date as TEXT in ISO8601 format (UTC)
  date TEXT NOT NULL DEFAULT (datetime('now')),
  created_at TEXT NOT NULL DEFAULT (datetime('now')),
  updated_at TEXT NOT NULL DEFAULT (datetime('now')),
  FOREIGN KEY (account_id) REFERENCES accounts (id)
);

CREATE TABLE income (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  title TEXT NOT NULL,
  amount REAL NOT NULL,
  category TEXT NOT NULL,
  account_id INTEGER NOT NULL,
  -- Store date as TEXT in ISO8601 format (UTC)
  date TEXT NOT NULL DEFAULT (datetime('now')),
  created_at TEXT NOT NULL DEFAULT (datetime('now')),
  updated_at TEXT NOT NULL DEFAULT (datetime('now')),
  FOREIGN KEY (account_id) REFERENCES accounts (id)
);

CREATE TABLE accounts (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  name TEXT NOT NULL,
  type TEXT NOT NULL,
  balance REAL NOT NULL DEFAULT 0.0,
  currency TEXT NOT NULL DEFAULT 'AFN',
  start_date TEXT,
  end_date TEXT,
  is_deleted INTEGER DEFAULT 0,
  -- Store date as TEXT in ISO8601 format (UTC)
  created_at TEXT NOT NULL DEFAULT (datetime('now')),
  updated_at TEXT NOT NULL DEFAULT (datetime('now'))
);

-- Index for better date-based queries
CREATE INDEX idx_expenses_date ON expenses(date);
CREATE INDEX idx_income_date ON income(date);