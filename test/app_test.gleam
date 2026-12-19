import app/test_db
import gleeunit

// Entry point for `gleam test`: starts the shared test database pool, then
// gleeunit finds every public function ending in `_test` in the test/
// folder and runs it.
pub fn main() -> Nil {
  test_db.start()
  gleeunit.main()
}
