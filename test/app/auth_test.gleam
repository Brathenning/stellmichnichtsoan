import app/auth
import gleam/crypto
import gleam/string

const hmac_test_key = <<123, 39, 64, 231>>

const hmac_test_key_alt = <<123, 39, 64, 1>>

pub fn normalize_email_test() {
  assert "anna@x.at" == auth.normalize_email(" Anna@x.at ")
}

pub fn normalize_hmac_test() {
  assert auth.email_hmac(hmac_test_key, "anna@x.at")
    == auth.email_hmac(hmac_test_key, " Anna@x.at ")
}

pub fn different_key_hmac_test() {
  assert auth.email_hmac(hmac_test_key, "anna@x.at")
    != auth.email_hmac(hmac_test_key_alt, "anna@x.at")
}

pub fn generate_code_length_test() {
  assert string.length(auth.generate_code()) == 6
}

pub fn regenerate_code_over_16_m_test() {
  assert auth.code_from_int(16_000_000) == Error(Nil)
  assert auth.code_from_int(15_999_999) == Ok("999999")
  assert auth.code_from_int(0) == Ok("000000")
  assert auth.code_from_int(42) == Ok("000042")
}

pub fn check_code_test() {
  let hash_code = auth.hash_code(hmac_test_key, "123456")
  assert auth.code_matches(hash_code, hmac_test_key, " 123456 ")
  assert !auth.code_matches(hash_code, hmac_test_key, "111111")
}
