//// Generic helpers for turning raw form values into typed values.
//// Form values arrive as a list of key/value strings (wisp's
//// `FormData.values` has exactly this shape), so no wisp import is needed.
//// Pure module: only gleam_stdlib imports allowed (DESIGN.md §5.1).

import gleam/int
import gleam/list
import gleam/option.{type Option, None, Some}
import gleam/result
import gleam/string

/// A problem with one form field; `field` is the form key.
pub type FieldError {
  FieldError(field: String, problem: Problem)
}

/// Language-neutral; the page turns these into DE/EN messages via i18n.
pub type Problem {
  Missing
  Invalid
  TooLong(max: Int)
}

/// Looks up a value by key. Whitespace is trimmed, and an empty value
/// counts as absent (an empty <input> still sends its key).
pub fn get(values: List(#(String, String)), key: String) -> Option(String) {
  case list.key_find(values, key) {
    Ok(value) ->
      case string.trim(value) {
        "" -> None
        trimmed -> Some(trimmed)
      }
    Error(Nil) -> None
  }
}

/// A field that must be present and parse successfully.
pub fn required(
  values: List(#(String, String)),
  key: String,
  parse: fn(String) -> Result(a, Nil),
) -> Result(a, FieldError) {
  case get(values, key) {
    None -> Error(FieldError(key, Missing))
    Some(raw) -> parse(raw) |> result.replace_error(FieldError(key, Invalid))
  }
}

/// A field that may be absent; if present, it must parse successfully.
pub fn optional(
  values: List(#(String, String)),
  key: String,
  parse: fn(String) -> Result(a, Nil),
) -> Result(Option(a), FieldError) {
  case get(values, key) {
    None -> Ok(None)
    Some(raw) ->
      case parse(raw) {
        Ok(value) -> Ok(Some(value))
        Error(Nil) -> Error(FieldError(key, Invalid))
      }
  }
}

/// Optional free text with a maximum length (in characters).
pub fn optional_text(
  values: List(#(String, String)),
  key: String,
  max_length: Int,
) -> Result(Option(String), FieldError) {
  case get(values, key) {
    None -> Ok(None)
    Some(text) ->
      case string.length(text) > max_length {
        True -> Error(FieldError(key, TooLong(max_length)))
        False -> Ok(Some(text))
      }
  }
}

/// A parser for whole numbers between min and max (inclusive).
pub fn int_in_range(min: Int, max: Int) -> fn(String) -> Result(Int, Nil) {
  fn(raw) {
    case int.parse(raw) {
      Ok(n) if n >= min && n <= max -> Ok(n)
      _ -> Error(Nil)
    }
  }
}

/// A parser for yes/no radio buttons (values "yes" and "no").
pub fn parse_yes_no(raw: String) -> Result(Bool, Nil) {
  case raw {
    "yes" -> Ok(True)
    "no" -> Ok(False)
    _ -> Error(Nil)
  }
}

/// The error of a result as a list: [] when Ok, [error] when Error.
/// Handy for collecting the errors of several fields with list.flatten.
pub fn errors(result: Result(a, FieldError)) -> List(FieldError) {
  case result {
    Ok(_) -> []
    Error(error) -> [error]
  }
}
