//// Working hours of the position (DESIGN.md §2.1).
//// Pure module: only gleam_stdlib imports allowed (DESIGN.md §5.1).

pub type WorkingHours {
  FullTime
  PartTime
  Flexible
}

pub fn to_string(hours: WorkingHours) -> String {
  case hours {
    FullTime -> "full_time"
    PartTime -> "part_time"
    Flexible -> "flexible"
  }
}

pub fn parse(value: String) -> Result(WorkingHours, Nil) {
  case value {
    "full_time" -> Ok(FullTime)
    "part_time" -> Ok(PartTime)
    "flexible" -> Ok(Flexible)
    _ -> Error(Nil)
  }
}

pub fn all() -> List(WorkingHours) {
  [FullTime, PartTime, Flexible]
}
