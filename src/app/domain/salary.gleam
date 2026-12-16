//// Salary bucketing (DESIGN.md §2.1.1): only the band is stored, never the
//// exact amount.
//// Pure module: only gleam_stdlib imports allowed (DESIGN.md §5.1).

import gleam/option.{None, Some}

/// A salary band: annual, in the country's currency.
/// `max: None` means open-ended (the top band, e.g. ">120k").
/// Stored as salary_min / salary_max in the database (max NULL when open).
pub type SalaryBand {
  SalaryBand(min: Int, max: option.Option(Int))
}

/// How the form asks for the salary in a country.
pub type SalaryInput {
  /// Monthly gross, paid 14 times a year (AT)
  MonthlyTimes14
  /// Annual gross
  Annual
}

/// Converts the amount the user entered into an annual amount.
pub fn to_annual(input: SalaryInput, amount: Int) -> Int {
  case input {
    MonthlyTimes14 -> amount * 14
    Annual -> amount
  }
}

/// Finds the band an annual amount falls into.
///
/// `boundaries` are the ascending limits between bands, e.g.
/// [30_000, 40_000, 50_000] describes the bands
/// 0–30k, 30–40k, 40–50k and 50k+ (open-ended).
/// Annual is bucketed min-inclusive, max-exclusive.
/// Negative amounts are an error.
pub fn band_for(boundaries: List(Int), annual: Int) -> Result(SalaryBand, Nil) {
  case annual < 0 {
    True -> Error(Nil)
    False -> do_band_for(boundaries, annual, 0)
  }
}

fn do_band_for(
  boundaries: List(Int),
  annual: Int,
  band_min: Int,
) -> Result(SalaryBand, Nil) {
  case boundaries {
    [] -> Ok(SalaryBand(min: band_min, max: None))
    [next, ..rest] ->
      case annual < next {
        True -> Ok(SalaryBand(min: band_min, max: Some(next)))
        False -> do_band_for(rest, annual, next)
      }
  }
}
