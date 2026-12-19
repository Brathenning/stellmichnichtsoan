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

/// A row you get from running the `list_fields` query
/// defined in `./src/app/sql/list_fields.sql`.
///
/// > 🐿️ This type definition was generated automatically using v4.7.0 of the
/// > [squirrel package](https://github.com/giacomocavalieri/squirrel).
///
pub type ListFieldsRow {
  ListFieldsRow(slug: String, name_de: String, name_en: String)
}

/// Runs the `list_fields` query
/// defined in `./src/app/sql/list_fields.sql`.
///
/// > 🐿️ This function was generated automatically using v4.7.0 of
/// > the [squirrel package](https://github.com/giacomocavalieri/squirrel).
///
pub fn list_fields(
  db: pog.Connection,
) -> Result(pog.Returned(ListFieldsRow), pog.QueryError) {
  let decoder = {
    use slug <- decode.field(0, decode.string)
    use name_de <- decode.field(1, decode.string)
    use name_en <- decode.field(2, decode.string)
    decode.success(ListFieldsRow(slug:, name_de:, name_en:))
  }

  "select slug, name_de, name_en from fields"
  |> pog.query
  |> pog.returning(decoder)
  |> pog.execute(db)
}
