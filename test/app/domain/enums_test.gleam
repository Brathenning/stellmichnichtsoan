//// Round-trip tests for the simple enum modules: every value must survive
//// to_string → parse, and unknown strings must be rejected.

import app/domain/experience_level
import app/domain/response_time
import app/domain/salary_source
import app/domain/salary_transparency
import app/domain/work_mode
import app/domain/working_hours
import gleam/list

fn round_trips(all: List(a), to_string: fn(a) -> String, parse) -> Bool {
  list.all(all, fn(value) { parse(to_string(value)) == Ok(value) })
}

pub fn experience_level_test() {
  assert round_trips(
    experience_level.all(),
    experience_level.to_string,
    experience_level.parse,
  )
  assert list.length(experience_level.all()) == 5
  assert experience_level.parse("junior") == Error(Nil)
}

pub fn salary_transparency_test() {
  assert round_trips(
    salary_transparency.all(),
    salary_transparency.to_string,
    salary_transparency.parse,
  )
  assert list.length(salary_transparency.all()) == 6
  assert salary_transparency.parse("") == Error(Nil)
}

pub fn salary_transparency_up_front_test() {
  let up_front =
    list.filter(salary_transparency.all(), salary_transparency.is_up_front)
  assert up_front
    == [salary_transparency.RangeInAd, salary_transparency.BeforeInterview]
}

pub fn salary_source_test() {
  assert round_trips(
    salary_source.all(),
    salary_source.to_string,
    salary_source.parse,
  )
  assert list.length(salary_source.all()) == 3
}

pub fn working_hours_test() {
  assert round_trips(
    working_hours.all(),
    working_hours.to_string,
    working_hours.parse,
  )
  assert list.length(working_hours.all()) == 3
}

pub fn response_time_test() {
  assert round_trips(
    response_time.all(),
    response_time.to_string,
    response_time.parse,
  )
  assert list.length(response_time.all()) == 4
}

pub fn work_mode_test() {
  assert round_trips(work_mode.all(), work_mode.to_string, work_mode.parse)
  assert list.length(work_mode.all()) == 3
}
