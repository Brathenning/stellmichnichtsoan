//// Database access for tests. Needs the test database: `just test-db`
//// (`just test` does that automatically).
////
//// One connection pool is shared by the whole test run: `start` is called
//// once from `app_test.main`, and `with_db` looks the pool up again. The
//// pool is stored in Erlang's `persistent_term`, a VM-wide key-value store
//// meant for values written once and read often.

import envoy
import gleam/erlang/atom.{type Atom}
import gleam/erlang/process
import gleam/result
import pog

/// Dev credentials from docker-compose.yml, not a secret.
const default_url = "postgres://app:app@localhost:5432/app_test"

/// Starts the shared pool. Call once, before any test runs.
pub fn start() -> Nil {
  let url = envoy.get("TEST_DATABASE_URL") |> result.unwrap(default_url)
  let assert Ok(config) = pog.url_config(process.new_name("test_db"), url)
  let assert Ok(pool) = pog.start(config |> pog.pool_size(2))
    as "test database not reachable: run `just test-db`"
  persistent_term_put(pool_key(), pool.data)
  Nil
}

/// Runs `body` with a connection inside a transaction that is always rolled
/// back afterwards, so every test starts with empty tables and leaves
/// nothing behind. A failing assert (panic) rolls back too.
pub fn with_db(body: fn(pog.Connection) -> Nil) -> Nil {
  let _ =
    pog.transaction(persistent_term_get(pool_key()), fn(db) {
      body(db)
      Error("roll back")
    })
  Nil
}

fn pool_key() -> Atom {
  atom.create("app_test_db_pool")
}

@external(erlang, "persistent_term", "put")
fn persistent_term_put(key: Atom, value: pog.Connection) -> Atom

@external(erlang, "persistent_term", "get")
fn persistent_term_get(key: Atom) -> pog.Connection
