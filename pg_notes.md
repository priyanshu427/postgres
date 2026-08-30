# Setup

### Intro

PostgreSQL is a relational database that structures data as relations between multiple tables. It operates using SQL as its primary query language. Upon installation, PostgreSQL automatically generates a default administrative database named `postgres`. For our environment, we are running the Postgres image inside an isolated Docker container. When creating new users and databases, it is important to remember that names starting with `pg_` are strictly reserved by Postgres for its internal engine. We interact with this database using the `docker exec` command to run processes inside the active container. By passing the `-i` and `-t` flags, we keep standard input open and allocate a proper terminal interface with syntax colors and autocompletion.

### Command Breakdown & Reference

Here is the anatomy of the Docker commands you will be using to interact with the database:
* **`docker exec`**: Instructs Docker to run a brand-new process inside an already running container.
* **`-i` (interactive)**: Keeps standard input (STDIN) open, allowing you to send keyboard input to the container.
* **`-t` (pseudo-TTY)**: Allocates a terminal interface so you get syntax colors, line breaks, autocompletion, and prompts instead of raw headless output.
* **`fastapi-postgres`**: The exact container name (or container ID) you want to enter.
* **`psql`**: The binary executable inside the container you want Docker to launch.
* **`-U <username>`**: The PostgreSQL username/role you want to connect as.
* **`-d <database>`**: The specific database you want to open directly.

| Command | Description |
| :--- | :--- |
| `docker exec -it fastapi-postgres psql -U bloguser -d blog` | Connects directly to the `blog` database as `bloguser`. |
| `docker exec -it fastapi-postgres psql -U postgres` | Connects to the database as the admin `postgres` user. |
| `docker exec -it fastapi-postgres bash` | Opens the container's terminal shell. |
| `docker exec -it fastapi-postgres psql -U postgres -c "CREATE USER pglearn WITH PASSWORD 'password123';"` | Creates a new user named `pglearn`. |
| `docker exec -it fastapi-postgres createdb -U postgres -O pglearn pgpractice` | Creates a new database named `pgpractice` owned by `pglearn`. |
| `docker exec -it fastapi-postgres psql -U postgres -c "GRANT ALL PRIVILEGES ON DATABASE pgpractice TO pglearn;"` | Grants all admin privileges on the new database to `pglearn` using the admin user `postgres`. |
| `docker exec -it fastapi-postgres psql -U pglearn -d pgpractice` | Connects directly to the `pgpractice` database as the new user `pglearn`. |
