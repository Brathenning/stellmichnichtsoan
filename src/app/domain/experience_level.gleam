//// Bucketed years of experience (DESIGN.md §2.1.1). Only the bucket is stored.
//// Pure module: only gleam_stdlib imports allowed (DESIGN.md §5.1).

pub type ExperienceLevel {
  /// Student or intern
  StudentIntern
  /// 0–2 years
  Entry
  /// 3–5 years
  Mid
  /// 6–9 years
  Senior
  /// 10+ years
  LeadPrincipal
}

pub fn to_string(level: ExperienceLevel) -> String {
  case level {
    StudentIntern -> "student_intern"
    Entry -> "entry"
    Mid -> "mid"
    Senior -> "senior"
    LeadPrincipal -> "lead_principal"
  }
}

pub fn parse(value: String) -> Result(ExperienceLevel, Nil) {
  case value {
    "student_intern" -> Ok(StudentIntern)
    "entry" -> Ok(Entry)
    "mid" -> Ok(Mid)
    "senior" -> Ok(Senior)
    "lead_principal" -> Ok(LeadPrincipal)
    _ -> Error(Nil)
  }
}

pub fn all() -> List(ExperienceLevel) {
  [StudentIntern, Entry, Mid, Senior, LeadPrincipal]
}
