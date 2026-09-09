# Setup

### Intro

PostgreSQL is a relational database that structures data as relations between multiple tables. It operates using SQL as its primary query language. Upon installation, PostgreSQL automatically generates a default administrative database named `postgres`. For our environment, we are running the Postgres image inside an isolated Docker container. When creating new users and databases, it is important to remember that names starting with `pg_` are strictly reserved by Postgres for its internal engine. We interact with this database using the `docker exec` command to run processes inside the active container. By passing the `-i` and `-t` flags, we keep standard input open and allocate a proper terminal interface with syntax colors and autocompletion.

### Command Breakdown & Reference

Here is the anatomy of the Docker commands you will be using to interact with the database:

- **`docker exec`**: Instructs Docker to run a brand-new process inside an already running container.
- **`-i` (interactive)**: Keeps standard input (STDIN) open, allowing you to send keyboard input to the container.
- **`-t` (pseudo-TTY)**: Allocates a terminal interface so you get syntax colors, line breaks, autocompletion, and prompts instead of raw headless output.
- **`fastapi-postgres`**: The exact container name (or container ID) you want to enter.
- **`psql`**: The binary executable inside the container you want Docker to launch.
- **`-U <username>`**: The PostgreSQL username/role you want to connect as.
- **`-d <database>`**: The specific database you want to open directly.

| Command                                                                                                          | Description                                                                                   |
| :--------------------------------------------------------------------------------------------------------------- | :-------------------------------------------------------------------------------------------- |
| `docker exec -it fastapi-postgres psql -U bloguser -d blog`                                                      | Connects directly to the `blog` database as `bloguser`.                                       |
| `docker exec -it fastapi-postgres psql -U postgres`                                                              | Connects to the database as the admin `postgres` user.                                        |
| `docker exec -it fastapi-postgres bash`                                                                          | Opens the container's terminal shell.                                                         |
| `docker exec -it fastapi-postgres psql -U postgres -c "CREATE USER pglearn WITH PASSWORD 'password123';"`        | Creates a new user named `pglearn`.                                                           |
| `docker exec -it fastapi-postgres createdb -U postgres -O pglearn pgpractice`                                    | Creates a new database named `pgpractice` owned by `pglearn`.                                 |
| `docker exec -it fastapi-postgres psql -U postgres -c "GRANT ALL PRIVILEGES ON DATABASE pgpractice TO pglearn;"` | Grants all admin privileges on the new database to `pglearn` using the admin user `postgres`. |
| `docker exec -it fastapi-postgres psql -U pglearn -d pgpractice`                                                 | Connects directly to the `pgpractice` database as the new user `pglearn`.                     |

**Database Management & Permissions**

- PostgreSQL will not execute a command until a semicolon (`;`) is provided.
- By default, PostgreSQL does not give the user permission to create a database; the `GRANT ALL` permission only applies inside the specific database it is assigned to.
- To grant database creation privileges, you must log in as a superuser (e.g., `postgres`).
- Use `\?` to open the help command section.

```sql
\l -- Lists all databases in the container
\c "database_name" -- Switches between databases under the same user
\c pgpractice postgres -- Connects as superuser postgres to the pgpractice database

ALTER USER pglearn CREATEDB; -- Grants the user permission to create databases
CREATE DATABASE trash; -- Creates a new database
DROP DATABASE trash; -- Deletes the entire database

Table Creation & ConstraintsConstraints ensure that when someone inserts a new record, it satisfies predefined rules.  A NOT NULL constraint specifies that a column must have a value.  The id uniquely identifies a row or person within the table.  The BIGSERIAL data type is a signed integer that auto-increments.

\d -- Describes all tables in the database
\d pgpractice -- Describes a specific table
DROP TABLE person; -- Deletes the table from the database

CREATE TABLE person(
    id BIGSERIAL NOT NULL PRIMARY KEY,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    gender VARCHAR(7) NOT NULL,
    date_of_birth DATE NOT NULL,
    email VARCHAR
);

Inserting Data & Executing FilesBecause a date is not a string, it must be represented using the DATE keyword.  Appending RETURNING * at the end of an insert statement gives the output of the created row.  Use mockaroo.com to generate mock data.  The \i FILE command executes commands from a file, but it will not work natively if psql is in a Docker container while the .sql file is on the host machine.

INSERT INTO person(first_name, last_name, gender, date_of_birth)
VALUES('Anne', 'Smith', 'FEMALE', DATE '1988-01-09') RETURNING *;
# Streams the SQL file directly into the container from the host
docker exec -i fastapi-postgres psql -U pglearn -d pgpractice < person.sql

Querying & FilteringSELECT is used for selecting columns; using * means selecting every column from the table.  DISTINCT removes duplicates from a query.  The WHERE clause filters columns based on specific conditions.  AND is used to chain multiple conditions that all need to be fulfilled, whereas OR means at least one condition must be true.  Comparison operators include =, =>, =<, and <> (not equal).  IN takes an array of parameters and returns matching results, preventing duplicate OR statements.  BETWEEN filters values between two points, such as dates.  LIKE uses % to match any following characters or patterns, and _ when specifying a single character amount.  ILIKE performs pattern matching that is case-insensitive.

SELECT * FROM person;
SELECT last_name FROM person;
SELECT DISTINCT country_of_birth FROM person;
SELECT 1 = 1; -- Returns true and provides a default column

SELECT * FROM person WHERE gender='Male' AND (country_of_birth = 'Poland' OR country_of_birth = 'China');
SELECT * FROM person WHERE country_of_birth IN ('Poland', 'France', 'Brazil');
SELECT * FROM person WHERE date_of_birth BETWEEN DATE '2000-05-11' AND '2012-06-18';

SELECT * FROM person WHERE email LIKE '%@redcross.%';
SELECT * FROM person WHERE email LIKE '___@redcross.%';
SELECT * FROM person WHERE email ILIKE '%@Redcross.%';

-- Returns true and provides a default column

SELECT * FROM person WHERE gender='Male' AND (country_of_birth = 'Poland' OR country_of_birth = 'China');
SELECT * FROM person WHERE country_of_birth IN ('Poland', 'France', 'Brazil');
SELECT * FROM person WHERE date_of_birth BETWEEN DATE '2000-05-11' AND '2012-06-18';

SELECT * FROM person WHERE email LIKE '%@redcross.%';
SELECT * FROM person WHERE email LIKE '___@redcross.%';
SELECT * FROM person WHERE email ILIKE '%@Redcross.%';
Sorting & PaginationORDER BY sorts data in a column in ascending or descending order.  By default, sorting is arranged in ascending order, but DESC can be used to specify descending order.  PostgreSQL processes multi-column ORDER BY clauses hierarchically from left to right, only sorting using the second argument if there is a tie.  If sorted by id (which cannot be duplicated), there is no conflict, and secondary sorting columns are ignored.  LIMIT specifies the number of records desired from the query.  OFFSET skips a specified amount of initial records.  FETCH FIRST x ROW ONLY performs the same action as LIMIT but adheres to SQL standards.

SELECT * FROM person ORDER BY country_of_birth;
SELECT * FROM person ORDER BY country_of_birth DESC;
SELECT * FROM person ORDER BY id, country_of_birth DESC;

SELECT * FROM person LIMIT 10;
SELECT * FROM person OFFSET 5 LIMIT 5;
SELECT * FROM person OFFSET 5 FETCH FIRST 5 ROW ONLY;

Aggregation & Grouping

GROUP BY collapses individual rows into distinct buckets[cite: 3].

Aggregate functions like COUNT(*) calculate a value for each bucket[cite: 3].

Rule: Any unaggregated column in a SELECT statement that is not included in the GROUP BY clause will throw an error, because PostgreSQL does not know which specific value to display in the single squashed row[cite: 3].

HAVING allows for extra filtering after the aggregation occurs[cite: 3].

SELECT country_of_birth, COUNT(*) FROM person GROUP BY country_of_birth;

-- Grouping by multiple columns creates separate sub-groups (e.g., Finland/Alice, Finland/Bob)
SELECT country_of_birth, first_name, COUNT(*) FROM person GROUP BY country_of_birth, first_name;

SELECT country_of_birth, COUNT(*) FROM person GROUP BY country_of_birth HAVING COUNT(*) > 5 ORDER BY country_of_birth;
```
