//// Database helpers that are not queries (those live in app/sql/*.sql).

import gleam/dynamic/decode
import gleam/int
import gleam/list
import gleam/string
import pog

/// A log line for a failed query. Leaves out ConstraintViolated's `detail`,
/// which contains row values (possibly personal data).
pub fn describe_error(error: pog.QueryError) -> String {
  "pog.QueryError: "
  <> case error {
    pog.ConstraintViolated(message:, constraint:, detail: _) ->
      "ConstraintViolated: message: "
      <> message
      <> "; constraint: "
      <> constraint
    pog.PostgresqlError(code:, name:, message:) ->
      "PostgresqlError: code: "
      <> code
      <> "; name: "
      <> name
      <> "; message: "
      <> message
    pog.UnexpectedArgumentCount(expected:, got:) ->
      "UnexpectedArgumentCount: expected: "
      <> int.to_string(expected)
      <> "; got: "
      <> int.to_string(got)
    pog.UnexpectedArgumentType(expected:, got:) ->
      "UnexpectedArgumentType: expected: " <> expected <> "; got: " <> got
    pog.UnexpectedResultType(errors) ->
      "UnexpectedResultType (run `just sql`?): "
      <> errors |> list.map(describe_decode_error) |> string.join(", ")
    pog.QueryTimeout -> "QueryTimeout"
    pog.ConnectionUnavailable -> "ConnectionUnavailable"
  }
}

/// e.g. "column 0: expected String, found Int". Type names only, no values.
fn describe_decode_error(error: decode.DecodeError) -> String {
  "column "
  <> string.join(error.path, ".")
  <> ": expected "
  <> error.expected
  <> ", found "
  <> error.found
}
