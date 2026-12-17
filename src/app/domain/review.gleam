//// A review and its validation (DESIGN.md §2.1, §6.5).
//// Pure module: only gleam_stdlib imports allowed (DESIGN.md §5.1).

import app/domain/form.{type FieldError}
import app/domain/outcome_stage.{type OutcomeStage}
import app/domain/response_time.{type ResponseTime}
import app/domain/salary_transparency.{type SalaryTransparency}
import app/domain/score.{type Score}
import gleam/int
import gleam/list
import gleam/option.{type Option}
import gleam/pair
import gleam/result
import gleam/string

pub const max_body_length = 5000

/// How many years back an application may lie (applied_year).
pub const max_years_back = 10

/// Most rounds selectable in the form; the highest option means "5 or more".
pub const max_rounds = 5

/// The "review" page of the basic form flow (DESIGN.md §6.5, step 2).
/// Company and country come from step 1; identifying attributes and
/// sub-scores from the optional "details" page.
///
/// Every `Option` field has a "prefer not to say" choice in the form
/// (an empty value), which becomes `None`.
pub type BasicReview {
  BasicReview(
    outcome: OutcomeStage,
    score_overall: Score,
    applied_year: Int,
    response_time: Option(ResponseTime),
    rounds: Option(Int),
    /// Only for rejections (outcome_stage.is_rejection); otherwise None.
    feedback_after_rejection: Option(Bool),
    salary_transparency: Option(SalaryTransparency),
    body: Option(String),
  )
}

/// Turns the raw form values into a BasicReview.
/// Reports *all* invalid fields at once, so the form can show every
/// message in one go. `current_year` is passed in to keep this pure.
///
/// Form keys: outcome_stage, score_overall, applied_year, response_time,
/// rounds, feedback_after_rejection ("yes"/"no"), salary_transparency, body.
pub fn validate_basic(
  values: List(#(String, String)),
  current_year: Int,
) -> Result(BasicReview, List(FieldError)) {
  let outcome_stage =
    form.required(values, "outcome_stage", outcome_stage.parse)
  let score_overall = form.required(values, "score_overall", score.parse)
  let applied_year =
    form.required(
      values,
      "applied_year",
      form.int_in_range(current_year - max_years_back, current_year),
    )
  let response_time =
    form.optional(values, "response_time", response_time.parse)
  let rounds = form.optional(values, "rounds", form.int_in_range(0, max_rounds))
  let feedback_after_rejection =
    form.optional(values, "feedback_after_rejection", form.parse_yes_no)
  let salary_transparency =
    form.optional(values, "salary_transparency", salary_transparency.parse)
  let body = form.optional_text(values, "body", max_body_length)
  case
    outcome_stage,
    score_overall,
    applied_year,
    response_time,
    rounds,
    feedback_after_rejection,
    salary_transparency,
    body
  {
    Ok(outcome_stage),
      Ok(score_overall),
      Ok(applied_year),
      Ok(response_time),
      Ok(rounds),
      Ok(feedback_after_rejection),
      Ok(salary_transparency),
      Ok(body)
    ->
      Ok(BasicReview(
        outcome: outcome_stage,
        score_overall: score_overall,
        applied_year: applied_year,
        response_time: response_time,
        rounds: rounds,
        feedback_after_rejection: case
          outcome_stage.is_rejection(outcome_stage)
        {
          True -> feedback_after_rejection
          False -> option.None
        },
        salary_transparency: salary_transparency,
        body: body,
      ))
    _, _, _, _, _, _, _, _ ->
      Error(
        list.flatten([
          form.errors(outcome_stage),
          form.errors(score_overall),
          form.errors(applied_year),
          form.errors(response_time),
          form.errors(rounds),
          form.errors(feedback_after_rejection),
          form.errors(salary_transparency),
          form.errors(body),
        ]),
      )
  }
}
