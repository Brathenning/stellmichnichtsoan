//// How a finished application ended (DESIGN.md §2.1).
//// Pure module: only gleam_stdlib imports allowed (DESIGN.md §5.1).

pub type OutcomeStage {
  Ghosted
  Withdrew
  RejectedNoInterview
  RejectedAfterScreening
  RejectedAfterInterviews
  OfferDeclined
  Hired
}

pub fn to_string(outcome_stage: OutcomeStage) -> String {
  case outcome_stage {
    Ghosted -> "ghosted"
    Withdrew -> "withdrew"
    RejectedNoInterview -> "rejected_no_interview"
    RejectedAfterScreening -> "rejected_after_screening"
    RejectedAfterInterviews -> "rejected_after_interviews"
    OfferDeclined -> "offer_declined"
    Hired -> "hired"
  }
}

pub fn parse(outcome_stage_string: String) -> Result(OutcomeStage, Nil) {
  case outcome_stage_string {
    "ghosted" -> Ok(Ghosted)
    "withdrew" -> Ok(Withdrew)
    "rejected_no_interview" -> Ok(RejectedNoInterview)
    "rejected_after_screening" -> Ok(RejectedAfterScreening)
    "rejected_after_interviews" -> Ok(RejectedAfterInterviews)
    "offer_declined" -> Ok(OfferDeclined)
    "hired" -> Ok(Hired)
    _ -> Error(Nil)
  }
}

/// The company rejected the applicant (the "feedback after rejection?"
/// question only applies to these stages).
pub fn is_rejection(stage: OutcomeStage) -> Bool {
  case stage {
    RejectedNoInterview | RejectedAfterScreening | RejectedAfterInterviews ->
      True
    Ghosted | Withdrew | OfferDeclined | Hired -> False
  }
}

pub fn all() -> List(OutcomeStage) {
  [
    Ghosted,
    Withdrew,
    RejectedNoInterview,
    RejectedAfterScreening,
    RejectedAfterInterviews,
    OfferDeclined,
    Hired,
  ]
}
