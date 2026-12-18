//// This module contains the code to run the sql queries defined in
//// `./src/app/sql`.
//// > 🐿️ This module was generated automatically using v4.7.0 of
//// > the [squirrel package](https://github.com/giacomocavalieri/squirrel).
////

import gleam/dynamic/decode
import pog

/// A row you get from running the `company_by_slug` query
/// defined in `./src/app/sql/company_by_slug.sql`.
///
/// > 🐿️ This type definition was generated automatically using v4.7.0 of the
/// > [squirrel package](https://github.com/giacomocavalieri/squirrel).
///
pub type CompanyBySlugRow {
  CompanyBySlugRow(name: String)
}

/// Runs the `company_by_slug` query
/// defined in `./src/app/sql/company_by_slug.sql`.
///
/// > 🐿️ This function was generated automatically using v4.7.0 of
/// > the [squirrel package](https://github.com/giacomocavalieri/squirrel).
///
pub fn company_by_slug(
  db: pog.Connection,
  slug: String,
) -> Result(pog.Returned(CompanyBySlugRow), pog.QueryError) {
  let decoder = {
    use name <- decode.field(0, decode.string)
    decode.success(CompanyBySlugRow(name:))
  }

  "select 
    name 
from 
    companies 
where 
    slug = $1 and approved;"
  |> pog.query
  |> pog.parameter(pog.text(slug))
  |> pog.returning(decoder)
  |> pog.execute(db)
}
