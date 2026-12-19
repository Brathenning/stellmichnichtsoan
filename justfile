# Project commands. Run `just` to list them.

# Load variables from .env (e.g. DATABASE_URL) into every recipe.
set dotenv-load

# List available recipes.
default:
    @just --list

# Start the dev database in the background.
db:
    docker compose up -d postgres

# Stop the dev database (data is kept in the volume).
db-stop:
    docker compose stop postgres

# Open a SQL shell inside the database container.
psql:
    docker compose exec postgres psql -U app app_dev

# Create a new, empty migration file in priv/migrations.
migration name:
    gleam run -m cigogne new --name {{name}}

# Apply all pending migrations.
migrate:
    gleam run -m cigogne all

# Roll back the last applied migration.
migrate-down:
    gleam run -m cigogne down

# Show which migrations are applied.
migrations:
    gleam run -m cigogne show

# Fill the dev database with example data (wipes companies first).
seed:
    docker compose exec -T postgres psql -U app app_dev -v ON_ERROR_STOP=1 < priv/dev/seed.sql

# Regenerate typed Gleam functions from src/app/sql/*.sql (needs a migrated DB).
sql:
    gleam run -m squirrel

# Run the app.
dev:
    gleam run

# Create the test database if missing and apply all migrations to it.
test-db:
    docker compose exec -T postgres psql -U app -d app_dev -tAc "select 1 from pg_database where datname = 'app_test'" | grep -q 1 || docker compose exec -T postgres createdb -U app app_test
    DATABASE_URL=postgres://app:app@localhost:5432/app_test gleam run -m cigogne all

# Drop and recreate the test database, e.g. after editing a migration that
# was already applied to it.
test-db-reset:
    docker compose exec -T postgres dropdb -U app --if-exists app_test
    just test-db

# Run the tests (prepares the test database first), then validate the HTML
# the tests wrote to build/html_check. The validator runs even when tests
# fail (e.g. an unaccepted snapshot), so you can check new HTML before
# accepting it; the recipe still fails if either step failed.
test: test-db
    status=0; gleam test || status=1; just html-check || status=1; exit $status

# Validate every page in build/html_check with the Nu Html Checker (the W3C
# validator) from Docker. Fails on any HTML error. The files are written by
# test/app/html_validity_test.gleam.
html-check:
    @ls build/html_check/*.html > /dev/null 2>&1 || { echo "error: no HTML files in build/html_check (run gleam test first)"; exit 1; }
    MSYS_NO_PATHCONV=1 docker run --rm -v "$(pwd -W 2>/dev/null || pwd)/build/html_check:/check" ghcr.io/validator/validator:latest java -jar /vnu.jar --errors-only /check

# Review new/changed view snapshots (accept or reject each diff).
snap:
    gleam run -m birdie

# Format the code and type-check it.
check:
    gleam format
    gleam build
