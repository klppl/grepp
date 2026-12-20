# Go: SQLite and data

The owner's apps use SQLite through `modernc.org/sqlite` (pure Go, so `CGO_ENABLED=0` works; the driver name is `"sqlite"`). Some keep the real data in files and treat the database as a derived index: check the project's AGENTS.md for which is the source of truth before writing anything.

## Opening the database

- Set pragmas on every connection through the DSN, not with a one-off `Exec` (it only reaches one pooled connection): `file:app.db?_pragma=journal_mode(WAL)&_pragma=busy_timeout(5000)&_pragma=foreign_keys(1)`.
- SQLite allows one writer at a time. Either a single pool with `SetMaxOpenConns(1)`, or a write pool of one connection plus a read pool. Without that, concurrent writes fail with "database is locked".
- Open once in `main`, pass `*sql.DB` down, close on shutdown after the HTTP server has stopped.

## Queries

- Placeholders always (`?`). Never build SQL with `fmt.Sprintf` from data; identifiers (sort columns) come from an allow list.
- The `Context` variants (`QueryContext`, `ExecContext`, `QueryRowContext`) with the request's context, so a cancelled request stops its query.
- `Exec` for statements that return no rows; `Query` returns rows that hold a connection until closed.
- After `QueryContext`: `defer rows.Close()`, scan in the loop, then check `rows.Err()`.
- `sql.ErrNoRows` is matched with `errors.Is` and turned into the package's not-found error.
- Nullable columns scan into `sql.Null[T]` (Go 1.22+) or pointers; pick one style per project.
- Times stored one way across the project (UTC as RFC 3339 text, or Unix seconds), converted at the edge.

## Transactions

- Several writes that must succeed together go in one transaction: `BeginTx`, `defer tx.Rollback()` (a no-op after commit), `Commit`.
- Keep transactions short: no network calls, AI requests or file downloads inside one; it blocks every other writer.
- For read-then-write on the same row, do it inside one transaction or as a single `UPDATE … WHERE` with a condition, and check `RowsAffected`.

## Schema and migrations

- Use the project's existing migration mechanism (often numbered `.sql` files embedded with `embed.FS` and applied at startup in a transaction, with the version in `PRAGMA user_version` or a table). Don't introduce a migration tool into a project that has none without asking.
- A migration is never edited after it has run anywhere; fix forward with a new one.
- Show the owner schema changes before applying them to real data: new tables, dropped columns, changed types, new indexes. SQLite's `ALTER TABLE` is limited; a table rebuild needs a copy, a rename and the foreign keys checked.
- Add an index for every column used to filter or join in a hot query, and check with `EXPLAIN QUERY PLAN`.
- `STRICT` tables for new tables, if the project uses them.

## Full-text search

SQLite FTS5 for search. Keep the FTS table in sync in the same transaction as the source rows (or with triggers if the project already does that), and make rebuilding the index a command (`<app> rebuild`) rather than a hope.

## Backups

- Never copy a live database file with `cp`: use `VACUUM INTO 'backup.db'` or the backup API, or Litestream if the project has it (check `litestream.yml`).
- A WAL database is three files (`.db`, `-wal`, `-shm`); volumes and backups must keep them together.

## Tests

A real database in `t.TempDir()` with the real migrations; see [go-tests](go-tests.md).
