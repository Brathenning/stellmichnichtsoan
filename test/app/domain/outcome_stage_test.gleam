import app/domain/outcome_stage.{
  Ghosted, Hired, OfferDeclined, RejectedAfterInterviews, RejectedAfterScreening,
  RejectedNoInterview, Withdrew,
}
import gleam/list

// The string form is what the database enum and HTML forms use (DESIGN.md §7).

pub fn to_string_test() {
  assert outcome_stage.to_string(Ghosted) == "ghosted"
  assert outcome_stage.to_string(RejectedAfterInterviews)
    == "rejected_after_interviews"
}

pub fn parse_valid_test() {
  assert outcome_stage.parse("offer_declined") == Ok(OfferDeclined)
}

pub fn parse_invalid_test() {
  assert outcome_stage.parse("fired") == Error(Nil)
  assert outcome_stage.parse("Ghosted") == Error(Nil)
  assert outcome_stage.parse("") == Error(Nil)
}

// Every stage must survive the trip to a string and back.
pub fn round_trip_test() {
  let all = [
    Ghosted, Withdrew, RejectedNoInterview, RejectedAfterScreening,
    RejectedAfterInterviews, OfferDeclined, Hired,
  ]
  assert outcome_stage.all() == all
  assert list.map(all, fn(stage) {
      outcome_stage.parse(outcome_stage.to_string(stage))
    })
    == list.map(all, Ok)
}
