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
