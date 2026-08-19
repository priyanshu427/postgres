# PostgreSQL & FastAPI Notes

PostgreSQL provides ACID compliance, fast indexing, and native JSON support.

### 1. Core Schema Setup
Here is a standard junction table with cascading deletes:

```sql
CREATE TABLE user_anime (
    user_id INT REFERENCES users(id) ON DELETE CASCADE,
    anime_id INT REFERENCES anime(id) ON DELETE CASCADE,
    rating INT CHECK (rating >= 1 AND rating <= 10),
    PRIMARY KEY (user_id, anime_id)
);
```

### 2. Quick Command Reference

| Command | Action |
| :--- | :--- |
| `\dt` | List all tables |
| `\d+ <table>` | Inspect table columns & constraints |
| `\l` | List all databases |

> **Note:** Always verify indexes with `EXPLAIN ANALYZE` before pushing queries to production.
