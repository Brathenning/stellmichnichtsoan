//// A rating from 1 to 5 (DESIGN.md §2.1).
//// Pure module: only gleam_stdlib imports allowed (DESIGN.md §5.1).

import gleam/int
import gleam/result

/// Opaque: other modules can't call the `Score` constructor, so the only
/// way to get a Score is `new` or `parse`, and every Score is 1–5.
pub opaque type Score {
  Score(Int)
}

pub fn new(value: Int) -> Result(Score, Nil) {
  case value >= 1 && value <= 5 {
    True -> Ok(Score(value))
    False -> Error(Nil)
  }
}

pub fn parse(value: String) -> Result(Score, Nil) {
  int.parse(value) |> result.try(new)
}

pub fn to_int(score: Score) -> Int {
  let Score(value) = score
  value
}
