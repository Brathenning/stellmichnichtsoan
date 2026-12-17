import app/domain/form.{FieldError, Invalid, Missing, TooLong}
import app/domain/outcome_stage
import app/domain/response_time
import app/domain/review
import app/domain/salary_transparency
import app/domain/score
import gleam/list
import gleam/option.{None, Some}
import gleam/string

const year = 2026

/// The smallest valid form: only the required fields.
/// Tests prepend values to override; list.key_find takes the first match.
fn valid_values() -> List(#(String, String)) {
  [
    #("outcome_stage", "ghosted"),
    #("score_overall", "2"),
    #("applied_year", "2025"),
  ]
}

pub fn minimal_valid_test() {
  let assert Ok(r) = review.validate_basic(valid_values(), year)
  assert r.outcome == outcome_stage.Ghosted
  assert score.to_int(r.score_overall) == 2
  assert r.applied_year == 2025
  assert r.response_time == None
  assert r.rounds == None
  assert r.feedback_after_rejection == None
  assert r.salary_transparency == None
  assert r.body == None
}

pub fn optional_fields_test() {
  let values = [
    #("response_time", "2_to_4_weeks"),
    #("rounds", "3"),
    #("salary_transparency", "when_asked"),
    #("body", "  Never heard back.  "),
    ..valid_values()
  ]
  let assert Ok(r) = review.validate_basic(values, year)
  assert r.response_time == Some(response_time.TwoToFourWeeks)
  assert r.rounds == Some(3)
  assert r.salary_transparency == Some(salary_transparency.WhenAsked)
  assert r.body == Some("Never heard back.")
}

/// "Prefer not to say" sends an empty value.
pub fn prefer_not_to_say_is_none_test() {
  let values = [
    #("response_time", ""),
    #("rounds", ""),
    #("salary_transparency", ""),
    #("body", "   "),
    ..valid_values()
  ]
  let assert Ok(r) = review.validate_basic(values, year)
  assert r.response_time == None
  assert r.rounds == None
  assert r.salary_transparency == None
  assert r.body == None
}

pub fn all_errors_are_reported_test() {
  let assert Error(errors) =
    review.validate_basic([#("score_overall", "9"), #("rounds", "7")], year)
  assert list.length(errors) == 4
  assert list.contains(errors, FieldError("outcome_stage", Missing))
  assert list.contains(errors, FieldError("applied_year", Missing))
  assert list.contains(errors, FieldError("score_overall", Invalid))
  assert list.contains(errors, FieldError("rounds", Invalid))
}

pub fn applied_year_range_test() {
  let with_year = fn(y) { [#("applied_year", y), ..valid_values()] }
  let assert Ok(_) = review.validate_basic(with_year("2016"), year)
  assert review.validate_basic(with_year("2027"), year)
    == Error([FieldError("applied_year", Invalid)])
  assert review.validate_basic(with_year("2015"), year)
    == Error([FieldError("applied_year", Invalid)])
}

pub fn feedback_kept_for_rejection_test() {
  let values = [
    #("outcome_stage", "rejected_after_interviews"),
    #("feedback_after_rejection", "no"),
    ..valid_values()
  ]
  let assert Ok(r) = review.validate_basic(values, year)
  assert r.feedback_after_rejection == Some(False)
}

/// The question is hidden for other outcomes, but a value selected before
/// switching the outcome is still sent; it must be dropped.
pub fn feedback_ignored_without_rejection_test() {
  let values = [
    #("outcome_stage", "hired"),
    #("feedback_after_rejection", "yes"),
    ..valid_values()
  ]
  let assert Ok(r) = review.validate_basic(values, year)
  assert r.feedback_after_rejection == None
}

pub fn body_too_long_test() {
  let values = [#("body", string.repeat("a", 5001)), ..valid_values()]
  assert review.validate_basic(values, year)
    == Error([FieldError("body", TooLong(5000))])
}

pub fn salary_transparency_bogus_test() {
  let values = [#("salary_transparency", "bogus"), ..valid_values()]
  assert review.validate_basic(values, year)
    == Error([FieldError("salary_transparency", Invalid)])
}
