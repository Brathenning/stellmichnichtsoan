import app/country_config
import app/i18n
import gleam/list
import gleam/option.{None, Some}
import gleam/uri

pub type Route {
  Home
  Login(expired: Bool)
  LoginCode(code: option.Option(String))
  Company(slug: String)
  CompanySearch(query: option.Option(String))
  Account
  Content(slug: String)
  Field(country: country_config.Country, slug: String)
}

/// Returns the relative path for a `Route` 
/// with the language prefixed
pub fn to_path(route: Route, lang: i18n.Lang) -> String {
  case route {
    Home -> i18n.path(lang, "/")
    Login(expired:) -> i18n.path(lang, login_path(expired))
    LoginCode(code:) -> i18n.path(lang, login_code_path(code))
    Company(slug:) -> i18n.path(lang, "/unternehmen/" <> slug)
    CompanySearch(query:) -> i18n.path(lang, company_search_path(query))
    Content(slug:) -> i18n.path(lang, "/" <> slug)
    Account -> i18n.path(lang, "/konto")
    Field(country:, slug:) -> i18n.path(lang, field_path(country, slug))
  }
}

fn field_path(country: country_config.Country, slug: String) -> String {
  "/" <> country_config.to_string(country) <> "/branchen/" <> slug
}

fn company_search_path(query: option.Option(String)) -> String {
  "/suche"
  <> case query {
    Some(query) -> "?" <> uri.query_to_string([#("q", query)])
    None -> ""
  }
}

fn login_path(expired: Bool) -> String {
  "/anmelden"
  <> case expired {
    True -> "?" <> uri.query_to_string([#("abgelaufen", "")])
    False -> ""
  }
}

fn login_code_path(code: option.Option(String)) -> String {
  "/anmelden/code"
  <> case code {
    Some(code) -> "?" <> uri.query_to_string([#("code", code)])
    None -> ""
  }
}

/// Parses a segmented path into `Some(Route)`, 
/// `None` if parser fails
pub fn parse(
  segments: List(String),
  query: List(#(String, String)),
) -> option.Option(Route) {
  case segments {
    [] -> Some(Home)
    ["anmelden"] -> Some(Login(expired: parse_login_expired(query)))
    ["anmelden", "code"] -> Some(LoginCode(code: parse_login_code_code(query)))
    ["konto"] -> Some(Account)
    ["suche"] -> Some(CompanySearch(query: parse_company_search(query)))
    ["unternehmen", slug] -> Some(Company(slug))
    [country, "branchen", slug] -> parse_field(country:, slug:)
    [slug] -> Some(Content(slug))
    _ -> None
  }
}

fn parse_field(
  country country: String,
  slug slug: String,
) -> option.Option(Route) {
  country_config.parse(country)
  |> option.from_result
  |> option.map(Field(_, slug))
}

fn parse_company_search(
  query: List(#(String, String)),
) -> option.Option(String) {
  list.key_find(query, "q") |> option.from_result
}

fn parse_login_code_code(
  query: List(#(String, String)),
) -> option.Option(String) {
  list.key_find(query, "code") |> option.from_result
}

fn parse_login_expired(query: List(#(String, String))) -> Bool {
  case list.key_find(query, "abgelaufen") {
    Ok(_) -> True
    Error(_) -> False
  }
}
