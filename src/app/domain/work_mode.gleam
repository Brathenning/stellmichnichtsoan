//// Where the work happens (DESIGN.md §2.1).
//// Pure module: only gleam_stdlib imports allowed (DESIGN.md §5.1).

pub type WorkMode {
  Remote
  Hybrid
  OnSite
}

pub fn to_string(mode: WorkMode) -> String {
  case mode {
    Remote -> "remote"
    Hybrid -> "hybrid"
    OnSite -> "on_site"
  }
}

pub fn parse(value: String) -> Result(WorkMode, Nil) {
  case value {
    "remote" -> Ok(Remote)
    "hybrid" -> Ok(Hybrid)
    "on_site" -> Ok(OnSite)
    _ -> Error(Nil)
  }
}

pub fn all() -> List(WorkMode) {
  [Remote, Hybrid, OnSite]
}
