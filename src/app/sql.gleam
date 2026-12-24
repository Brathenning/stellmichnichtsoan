//// This module contains the code to run the sql queries defined in
//// `./src/app/sql`.
//// > 🐿️ This module was generated automatically using v4.7.0 of
//// > the [squirrel package](https://github.com/giacomocavalieri/squirrel).
////

import gleam/dynamic/decode
import gleam/option.{type Option}
import pog

/// A row you get from running the `account_id_by_token_hash` query
/// defined in `./src/app/sql/account_id_by_token_hash.sql`.
///
/// > 🐿️ This type definition was generated automatically using v4.7.0 of the
/// > [squirrel package](https://github.com/giacomocavalieri/squirrel).
///
pub type AccountIdByTokenHashRow {
  AccountIdByTokenHashRow(account_id: Int)
}

/// Runs the `account_id_by_token_hash` query
/// defined in `./src/app/sql/account_id_by_token_hash.sql`.
///
/// > 🐿️ This function was generated automatically using v4.7.0 of
/// > the [squirrel package](https://github.com/giacomocavalieri/squirrel).
///
pub fn account_id_by_token_hash(
  db: pog.Connection,
  token_hash: BitArray,
) -> Result(pog.Returned(AccountIdByTokenHashRow), pog.QueryError) {
  let decoder = {
    use account_id <- decode.field(0, decode.int)
    decode.success(AccountIdByTokenHashRow(account_id:))
  }

  "select 
    account_id 
from 
    sessions 
where 
    token_hash = $1 and expires_at > now();"
  |> pog.query
  |> pog.parameter(pog.bytea(token_hash))
  |> pog.returning(decoder)
  |> pog.execute(db)
}

/// A row you get from running the `claim_login_attempts` query
/// defined in `./src/app/sql/claim_login_attempts.sql`.
///
/// > 🐿️ This type definition was generated automatically using v4.7.0 of the
/// > [squirrel package](https://github.com/giacomocavalieri/squirrel).
///
pub type ClaimLoginAttemptsRow {
  ClaimLoginAttemptsRow(code_hash: BitArray)
}

/// Runs the `claim_login_attempts` query
/// defined in `./src/app/sql/claim_login_attempts.sql`.
///
/// > 🐿️ This function was generated automatically using v4.7.0 of
/// > the [squirrel package](https://github.com/giacomocavalieri/squirrel).
///
pub fn claim_login_attempts(
  db: pog.Connection,
  email_hmac: BitArray,
) -> Result(pog.Returned(ClaimLoginAttemptsRow), pog.QueryError) {
  let decoder = {
    use code_hash <- decode.field(0, decode.bit_array)
    decode.success(ClaimLoginAttemptsRow(code_hash:))
  }

  "update login_codes set attempts = attempts + 1
where email_hmac = $1 and expires_at > now() and attempts < 5
returning code_hash;"
  |> pog.query
  |> pog.parameter(pog.bytea(email_hmac))
  |> pog.returning(decoder)
  |> pog.execute(db)
}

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

/// A row you get from running the `count_login_requests` query
/// defined in `./src/app/sql/count_login_requests.sql`.
///
/// > 🐿️ This type definition was generated automatically using v4.7.0 of the
/// > [squirrel package](https://github.com/giacomocavalieri/squirrel).
///
pub type CountLoginRequestsRow {
  CountLoginRequestsRow(requests_in_15_minutes: Int, requests_in_day: Int)
}

/// Runs the `count_login_requests` query
/// defined in `./src/app/sql/count_login_requests.sql`.
///
/// > 🐿️ This function was generated automatically using v4.7.0 of
/// > the [squirrel package](https://github.com/giacomocavalieri/squirrel).
///
pub fn count_login_requests(
  db: pog.Connection,
  email_hmac: BitArray,
) -> Result(pog.Returned(CountLoginRequestsRow), pog.QueryError) {
  let decoder = {
    use requests_in_15_minutes <- decode.field(0, decode.int)
    use requests_in_day <- decode.field(1, decode.int)
    decode.success(CountLoginRequestsRow(
      requests_in_15_minutes:,
      requests_in_day:,
    ))
  }

  "select
  count(*) filter (where requested_at > now() - interval '15 minutes') as requests_in_15_minutes,
  count(*) as requests_in_day
from login_requests
where email_hmac = $1
  and requested_at > now() - interval '1 day'"
  |> pog.query
  |> pog.parameter(pog.bytea(email_hmac))
  |> pog.returning(decoder)
  |> pog.execute(db)
}

/// Runs the `delete_all_session` query
/// defined in `./src/app/sql/delete_all_session.sql`.
///
/// > 🐿️ This function was generated automatically using v4.7.0 of
/// > the [squirrel package](https://github.com/giacomocavalieri/squirrel).
///
pub fn delete_all_session(
  db: pog.Connection,
  arg_1: Int,
) -> Result(pog.Returned(Nil), pog.QueryError) {
  let decoder = decode.map(decode.dynamic, fn(_) { Nil })

  "delete from 
    sessions
where
   account_id = $1;"
  |> pog.query
  |> pog.parameter(pog.int(arg_1))
  |> pog.returning(decoder)
  |> pog.execute(db)
}

/// Runs the `delete_login_code` query
/// defined in `./src/app/sql/delete_login_code.sql`.
///
/// > 🐿️ This function was generated automatically using v4.7.0 of
/// > the [squirrel package](https://github.com/giacomocavalieri/squirrel).
///
pub fn delete_login_code(
  db: pog.Connection,
  arg_1: BitArray,
) -> Result(pog.Returned(Nil), pog.QueryError) {
  let decoder = decode.map(decode.dynamic, fn(_) { Nil })

  "delete from
    login_codes
where
 email_hmac = $1;"
  |> pog.query
  |> pog.parameter(pog.bytea(arg_1))
  |> pog.returning(decoder)
  |> pog.execute(db)
}

/// Runs the `delete_session` query
/// defined in `./src/app/sql/delete_session.sql`.
///
/// > 🐿️ This function was generated automatically using v4.7.0 of
/// > the [squirrel package](https://github.com/giacomocavalieri/squirrel).
///
pub fn delete_session(
  db: pog.Connection,
  arg_1: BitArray,
) -> Result(pog.Returned(Nil), pog.QueryError) {
  let decoder = decode.map(decode.dynamic, fn(_) { Nil })

  "delete from 
    sessions
where
   token_hash = $1;"
  |> pog.query
  |> pog.parameter(pog.bytea(arg_1))
  |> pog.returning(decoder)
  |> pog.execute(db)
}

/// Runs the `insert_login_requests` query
/// defined in `./src/app/sql/insert_login_requests.sql`.
///
/// > 🐿️ This function was generated automatically using v4.7.0 of
/// > the [squirrel package](https://github.com/giacomocavalieri/squirrel).
///
pub fn insert_login_requests(
  db: pog.Connection,
  arg_1: BitArray,
) -> Result(pog.Returned(Nil), pog.QueryError) {
  let decoder = decode.map(decode.dynamic, fn(_) { Nil })

  "insert into login_requests (email_hmac) values
($1);"
  |> pog.query
  |> pog.parameter(pog.bytea(arg_1))
  |> pog.returning(decoder)
  |> pog.execute(db)
}

/// Runs the `insert_session` query
/// defined in `./src/app/sql/insert_session.sql`.
///
/// > 🐿️ This function was generated automatically using v4.7.0 of
/// > the [squirrel package](https://github.com/giacomocavalieri/squirrel).
///
pub fn insert_session(
  db: pog.Connection,
  arg_1: BitArray,
  arg_2: Int,
) -> Result(pog.Returned(Nil), pog.QueryError) {
  let decoder = decode.map(decode.dynamic, fn(_) { Nil })

  "insert into 
    sessions (token_hash,account_id) 
values
    ($1,$2);"
  |> pog.query
  |> pog.parameter(pog.bytea(arg_1))
  |> pog.parameter(pog.int(arg_2))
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

/// A row you get from running the `upsert_account` query
/// defined in `./src/app/sql/upsert_account.sql`.
///
/// > 🐿️ This type definition was generated automatically using v4.7.0 of the
/// > [squirrel package](https://github.com/giacomocavalieri/squirrel).
///
pub type UpsertAccountRow {
  UpsertAccountRow(id: Int)
}

/// Runs the `upsert_account` query
/// defined in `./src/app/sql/upsert_account.sql`.
///
/// > 🐿️ This function was generated automatically using v4.7.0 of
/// > the [squirrel package](https://github.com/giacomocavalieri/squirrel).
///
pub fn upsert_account(
  db: pog.Connection,
  arg_1: BitArray,
) -> Result(pog.Returned(UpsertAccountRow), pog.QueryError) {
  let decoder = {
    use id <- decode.field(0, decode.int)
    decode.success(UpsertAccountRow(id:))
  }

  "insert into accounts (email_hmac) values
($1) on conflict (email_hmac) do update set email_hmac = excluded.email_hmac
returning id;"
  |> pog.query
  |> pog.parameter(pog.bytea(arg_1))
  |> pog.returning(decoder)
  |> pog.execute(db)
}

/// Runs the `upsert_login_code` query
/// defined in `./src/app/sql/upsert_login_code.sql`.
///
/// > 🐿️ This function was generated automatically using v4.7.0 of
/// > the [squirrel package](https://github.com/giacomocavalieri/squirrel).
///
pub fn upsert_login_code(
  db: pog.Connection,
  arg_1: BitArray,
  arg_2: BitArray,
) -> Result(pog.Returned(Nil), pog.QueryError) {
  let decoder = decode.map(decode.dynamic, fn(_) { Nil })

  "insert into login_codes (email_hmac,code_hash,expires_at,attempts) values
($1, $2, now() + interval '10 minutes', 0)
on conflict (email_hmac) do update set expires_at = now() + interval '10 minutes',attempts = 0,code_hash=excluded.code_hash;"
  |> pog.query
  |> pog.parameter(pog.bytea(arg_1))
  |> pog.parameter(pog.bytea(arg_2))
  |> pog.returning(decoder)
  |> pog.execute(db)
}
