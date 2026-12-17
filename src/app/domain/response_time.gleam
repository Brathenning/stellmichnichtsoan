//// Time until the company first responded, as a range (DESIGN.md §2.1.1).
//// Pure module: only gleam_stdlib imports allowed (DESIGN.md §5.1).

pub type ResponseTime {
  UnderOneWeek
  OneToTwoWeeks
  TwoToFourWeeks
  OverFourWeeks
}

pub fn to_string(time: ResponseTime) -> String {
  case time {
    UnderOneWeek -> "under_1_week"
    OneToTwoWeeks -> "1_to_2_weeks"
    TwoToFourWeeks -> "2_to_4_weeks"
    OverFourWeeks -> "over_4_weeks"
  }
}

pub fn parse(value: String) -> Result(ResponseTime, Nil) {
  case value {
    "under_1_week" -> Ok(UnderOneWeek)
    "1_to_2_weeks" -> Ok(OneToTwoWeeks)
    "2_to_4_weeks" -> Ok(TwoToFourWeeks)
    "over_4_weeks" -> Ok(OverFourWeeks)
    _ -> Error(Nil)
  }
}

pub fn all() -> List(ResponseTime) {
  [UnderOneWeek, OneToTwoWeeks, TwoToFourWeeks, OverFourWeeks]
}
