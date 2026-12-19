//// Database access for tests. Needs the test database: `just test-db`
//// (`just test` does that automatically).

import envoy
import gleam/erlang/atom
import gleam/erlang/process
import gleam/result
import pog

/// Dev credentials from docker-compose.yml, not a secret.
const default_url = "postgres://app:app@localhost:5432/app_test"

/// Runs `body` with a connection inside a transaction that is always rolled
/// back afterwards, so every test starts with empty tables and leaves
/// nothing behind. A failing assert (panic) rolls back too.
pub fn with_db(body: fn(pog.Connection) -> Nil) -> Nil {
  let url = envoy.get("TEST_DATABASE_URL") |> result.unwrap(default_url)
  let assert Ok(config) = pog.url_config(process.new_name("test_db"), url)
  let assert Ok(pool) = pog.start(config |> pog.pool_size(1))
    as "test database not reachable: run `just test-db`"

  let _ =
    pog.transaction(pool.data, fn(db) {
      body(db)
      Error("roll back")
    })

  // Stop the pool with reason `shutdown`: OTP's orderly stop, which (unlike
  // `kill`) logs no crash reports.
  process.unlink(pool.pid)
  process.send_abnormal_exit(pool.pid, atom.create("shutdown"))
}
