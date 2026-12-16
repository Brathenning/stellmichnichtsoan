//// Everything that differs between countries lives here (DESIGN.md §2.4).
//// Adding a country = one new variant; the compiler then points to every
//// `case` that must handle it.
//// Pure module: only gleam_stdlib imports allowed (DESIGN.md §5.1).

import app/domain/salary.{type SalaryInput}
import app/domain/salary_transparency.{type SalaryTransparency}

pub type Country {
  AT
}

pub type CountryConfig {
  CountryConfig(
    currency: String,
    salary_input: SalaryInput,
    /// Ascending limits between salary bands (annual), see salary.band_for.
    salary_band_boundaries: List(Int),
    salary_transparency_options: List(SalaryTransparency),
  )
}

pub fn config(country: Country) -> CountryConfig {
  case country {
    AT ->
      CountryConfig(
        currency: "EUR",
        salary_input: salary.MonthlyTimes14,
        // <30k · 30–40k · … · 110–120k · >120k
        salary_band_boundaries: [
          30_000, 40_000, 50_000, 60_000, 70_000, 80_000, 90_000, 100_000,
          110_000, 120_000,
        ],
        salary_transparency_options: salary_transparency.all(),
      )
  }
}

/// ISO 3166-1 code as used in URLs (lowercase) and the database (uppercase).
pub fn to_string(country: Country) -> String {
  case country {
    AT -> "at"
  }
}

/// Parses a country code from a URL segment, e.g. "at".
pub fn parse(value: String) -> Result(Country, Nil) {
  case value {
    "at" -> Ok(AT)
    _ -> Error(Nil)
  }
}
