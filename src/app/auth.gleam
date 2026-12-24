//// Authentification helpers using `gleam/crypto`

import gleam/bit_array
import gleam/crypto
import gleam/int
import gleam/string

pub const login_cookie = "login-email"

pub const session_cookie = "session-id"

pub const session_cookie_length = 1_296_000

pub fn normalize_email(email: String) -> String {
  email |> string.trim() |> string.lowercase()
}

pub fn email_hmac(key: BitArray, email: String) -> BitArray {
  crypto.hmac(bit_array.from_string(normalize_email(email)), crypto.Sha256, key)
}

pub fn generate_code() -> String {
  let assert <<n:24>> = crypto.strong_random_bytes(3)
  case code_from_int(n) {
    Ok(code) -> code
    Error(_) -> generate_code()
  }
}

@internal
pub fn code_from_int(n: Int) -> Result(String, Nil) {
  case n < 16_000_000 {
    True -> Ok(string.pad_start(int.to_string(n % 1_000_000), 6, "0"))
    False -> Error(Nil)
  }
}

pub fn hash_code(key: BitArray, code: String) -> BitArray {
  crypto.hmac(bit_array.from_string(string.trim(code)), crypto.Sha256, key)
}

pub fn hash_token(token: BitArray) -> BitArray {
  crypto.hash(crypto.Sha256, token)
}

pub fn code_matches(
  stored_hash: BitArray,
  key: BitArray,
  entered_code: String,
) -> Bool {
  crypto.secure_compare(stored_hash, hash_code(key, entered_code))
}
