import gleeunit

// Entry point for `gleam test`: gleeunit finds every public function
// ending in `_test` in the test/ folder and runs it.
pub fn main() -> Nil {
  gleeunit.main()
}
