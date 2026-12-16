import app/domain/salary.{Annual, MonthlyTimes14, SalaryBand}
import gleam/option.{None, Some}

const boundaries = [30_000, 40_000, 50_000]

pub fn to_annual_test() {
  assert salary.to_annual(MonthlyTimes14, 4000) == 56_000
  assert salary.to_annual(Annual, 56_000) == 56_000
}

pub fn band_in_the_middle_test() {
  assert salary.band_for(boundaries, 35_000)
    == Ok(SalaryBand(min: 30_000, max: Some(40_000)))
}

pub fn lowest_band_test() {
  assert salary.band_for(boundaries, 12_000)
    == Ok(SalaryBand(min: 0, max: Some(30_000)))
}

pub fn top_band_is_open_test() {
  assert salary.band_for(boundaries, 250_000)
    == Ok(SalaryBand(min: 50_000, max: None))
}

pub fn negative_amount_test() {
  assert salary.band_for(boundaries, -1) == Error(Nil)
}

pub fn annual_exactly_on_boundary_test() {
  assert salary.band_for(boundaries, 40_000)
    == Ok(SalaryBand(min: 40_000, max: Some(50_000)))
}
