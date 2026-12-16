//// Where the reported salary band came from (DESIGN.md §2.1).
//// Pure module: only gleam_stdlib imports allowed (DESIGN.md §5.1).

pub type SalarySource {
  Posting
  Interview
  Offer
}

pub fn to_string(source: SalarySource) -> String {
  case source {
    Posting -> "posting"
    Interview -> "interview"
    Offer -> "offer"
  }
}

pub fn parse(value: String) -> Result(SalarySource, Nil) {
  case value {
    "posting" -> Ok(Posting)
    "interview" -> Ok(Interview)
    "offer" -> Ok(Offer)
    _ -> Error(Nil)
  }
}

pub fn all() -> List(SalarySource) {
  [Posting, Interview, Offer]
}
