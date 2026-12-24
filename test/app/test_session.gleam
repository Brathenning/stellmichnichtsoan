import app/auth
import app/sql
import app/test_context
import gleam/bit_array
import pog

pub fn session_token_string() -> String {
  bit_array.base64_encode(session_token, False)
}

pub const session_token = <<"test-session-token-0123456789abc":utf8>>

pub fn create_session(db: pog.Connection, email: String) -> String {
  let encrypted_email = auth.email_hmac(test_context.email_hmac_key, email)
  let assert Ok(account_id) = sql.upsert_account(db, encrypted_email)
  let assert [row] = account_id.rows
  let cookie_token_hash = auth.hash_token(session_token)
  let assert Ok(_) = sql.insert_session(db, cookie_token_hash, row.id)
  session_token_string()
}
