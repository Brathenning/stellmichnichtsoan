//// How openly a company handled salary (DESIGN.md §2.1.2).
//// Variants are ordered from most to least transparent.
//// Pure module: only gleam_stdlib imports allowed (DESIGN.md §5.1).

pub type SalaryTransparency {
  /// Realistic range in the job ad
  RangeInAd
  /// Only the legal minimum in the ad (AT)
  MinimumOnly
  /// Not in the ad, but stated before the first interview
  BeforeInterview
  /// Only when the applicant asked
  WhenAsked
  /// Only with the offer
  AtOffer
  /// Never disclosed
  Never
}

pub fn to_string(transparency: SalaryTransparency) -> String {
  case transparency {
    RangeInAd -> "range_in_ad"
    MinimumOnly -> "minimum_only"
    BeforeInterview -> "before_interview"
    WhenAsked -> "when_asked"
    AtOffer -> "at_offer"
    Never -> "never"
  }
}

pub fn parse(value: String) -> Result(SalaryTransparency, Nil) {
  case value {
    "range_in_ad" -> Ok(RangeInAd)
    "minimum_only" -> Ok(MinimumOnly)
    "before_interview" -> Ok(BeforeInterview)
    "when_asked" -> Ok(WhenAsked)
    "at_offer" -> Ok(AtOffer)
    "never" -> Ok(Never)
    _ -> Error(Nil)
  }
}

pub fn all() -> List(SalaryTransparency) {
  [RangeInAd, MinimumOnly, BeforeInterview, WhenAsked, AtOffer, Never]
}

/// Counts towards the headline metric "% realistic salary range up front".
pub fn is_up_front(transparency: SalaryTransparency) -> Bool {
  case transparency {
    RangeInAd | BeforeInterview -> True
    MinimumOnly | WhenAsked | AtOffer | Never -> False
  }
}
