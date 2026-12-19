//// This module contains the code to run the sql queries defined in
//// `./src/app/sql`.
//// > 🐿️ This module was generated automatically using v4.7.0 of
//// > the [squirrel package](https://github.com/giacomocavalieri/squirrel).
////

import gleam/dynamic/decode
import gleam/option.{type Option}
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
  ListFieldsRow(
    slug: String,
    name_de: String,
    name_en: String,
    area_name_de: String,
    area_name_en: String,
    area_description_de: Option(String),
    area_description_en: Option(String),
    area: String,
  )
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
    use area_name_de <- decode.field(3, decode.string)
    use area_name_en <- decode.field(4, decode.string)
    use area_description_de <- decode.field(5, decode.optional(decode.string))
    use area_description_en <- decode.field(6, decode.optional(decode.string))
    use area <- decode.field(7, decode.string)
    decode.success(ListFieldsRow(
      slug:,
      name_de:,
      name_en:,
      area_name_de:,
      area_name_en:,
      area_description_de:,
      area_description_en:,
      area:,
    ))
  }

  "select 
    fields.slug, 
    fields.name_de, 
    fields.name_en, 
    areas.name_de as area_name_de, 
    areas.name_en as area_name_en, 
    areas.description_de as area_description_de, 
    areas.description_en as area_description_en, 
    areas.slug as area 
from 
    fields 
inner join 
    areas 
on 
    fields.area = areas.slug"
  |> pog.query
  |> pog.returning(decoder)
  |> pog.execute(db)
}

/// A row you get from running the `search_companies` query
/// defined in `./src/app/sql/search_companies.sql`.
///
/// > 🐿️ This type definition was generated automatically using v4.7.0 of the
/// > [squirrel package](https://github.com/giacomocavalieri/squirrel).
///
pub type SearchCompaniesRow {
  SearchCompaniesRow(slug: String, name: String)
}

/// Runs the `search_companies` query
/// defined in `./src/app/sql/search_companies.sql`.
///
/// > 🐿️ This function was generated automatically using v4.7.0 of
/// > the [squirrel package](https://github.com/giacomocavalieri/squirrel).
///
pub fn search_companies(
  db: pog.Connection,
  arg_1: String,
) -> Result(pog.Returned(SearchCompaniesRow), pog.QueryError) {
  let decoder = {
    use slug <- decode.field(0, decode.string)
    use name <- decode.field(1, decode.string)
    decode.success(SearchCompaniesRow(slug:, name:))
  }

  "select 
    slug,
    name
from
    companies
where approved
  and ( immutable_unaccent(lower($1)) <% immutable_unaccent(lower(name))          -- typo-tolerant, matches part of the name
     or immutable_unaccent(lower(name)) like '%' || immutable_unaccent(lower($1)) || '%' )   -- exact substring
order by word_similarity(immutable_unaccent(lower($1)), immutable_unaccent(lower(name))) desc
limit 20"
  |> pog.query
  |> pog.parameter(pog.text(arg_1))
  |> pog.returning(decoder)
  |> pog.execute(db)
}
