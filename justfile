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

# Regenerate typed Gleam functions from src/app/sql/*.sql (needs a migrated DB).
sql:
    gleam run -m squirrel

# Run the app.
dev:
    gleam run

# Run the tests.
test:
    gleam test

# Review new/changed view snapshots (accept or reject each diff).
snap:
    gleam run -m birdie

# Format the code and type-check it.
check:
    gleam format
    gleam build
