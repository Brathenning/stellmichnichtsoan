//// The One Time Code Page:
//// `Get`: A form for a six digit code
//// `Post`: validate code, add session cookie
//// redirect to account

import app/auth
import app/db
import app/i18n
import app/paths
import app/respond
import app/sql
import app/web
import gleam/bit_array
import gleam/bool
import gleam/crypto
import gleam/http
import gleam/int
import gleam/list
import gleam/option
import gleam/result
import gleam/string
import lustre/attribute
import lustre/element.{type Element}
import lustre/element/html
import pog
import wisp

@internal
pub type CodeInput {
  Missing
  Invalid(code: String)
  Valid(code: String)
}

@internal
pub type LoginCodeError {
  DBError(pog.QueryError)
  CookieDecodeError
  TooManyAttempts
  WrongCode
}

@internal
pub type FormState {
  Fresh
  InvalidCode
  PrefillCode(code: String)
}

pub fn handle(
  req: wisp.Request,
  code: option.Option(String),
  ctx: web.Context,
) -> wisp.Response {
  let cookie = wisp.get_cookie(req, auth.login_cookie, wisp.Signed)
  case req.method, code {
    http.Get, option.None -> form_page(ctx, Fresh, cookie)
    http.Get, option.Some(code) -> form_page(ctx, PrefillCode(code), cookie)
    http.Post, _ -> handle_post(req, cookie, ctx)
    _, _ -> wisp.method_not_allowed([http.Get, http.Post])
  }
}

fn form_page(
  ctx: web.Context,
  state: FormState,
  cookie: Result(String, Nil),
) -> wisp.Response {
  use <- bool.guard(
    when: result.is_error(cookie),
    return: wisp.redirect(paths.to_path(paths.Login(expired: False), ctx.lang)),
  )
  let status = case state {
    Fresh | PrefillCode(_) -> 200
    InvalidCode -> 422
  }
  respond.page_with_status(
    title: i18n.t(ctx.lang, i18n.LoginTitle),
    description: i18n.t(ctx.lang, i18n.LoginDescription),
    ctx: ctx,
    body: view(state, ctx.lang),
    status: status,
  )
}

fn handle_post(
  req: wisp.Request,
  cookie: Result(String, Nil),
  ctx: web.Context,
) -> wisp.Response {
  use <- bool.guard(
    when: result.is_error(cookie),
    return: wisp.redirect(paths.to_path(paths.Login(expired: True), ctx.lang)),
  )
  use form <- wisp.require_form(req)
  let state = case list.key_find(form.values, "code") {
    Error(_) -> Missing
    Ok(code) -> {
      case string.length(code) == 6, int.parse(code) {
        True, Ok(_) -> Valid(code)
        _, _ -> Invalid(code)
      }
    }
  }
  case state {
    Missing -> wisp.bad_request("")
    Invalid(_) -> form_page(ctx, InvalidCode, cookie)
    Valid(code) -> handle_code(req, code, cookie, ctx)
  }
}

fn handle_code(
  req: wisp.Request,
  code: String,
  cookie: Result(String, Nil),
  ctx: web.Context,
) -> wisp.Response {
  let assert Ok(cookie) = cookie
  case do_handle_code(req, code, cookie, ctx) {
    Ok(response) -> response
    Error(DBError(e)) -> {
      wisp.log_error(db.describe_error(e))
      wisp.internal_server_error()
    }
    Error(CookieDecodeError) -> {
      wisp.log_error("Couldn't decode Cookie")
      wisp.internal_server_error()
    }
    Error(TooManyAttempts) -> todo
    Error(WrongCode) -> todo
  }
}

fn do_handle_code(
  req: wisp.Request,
  code: String,
  cookie: String,
  ctx: web.Context,
) -> Result(wisp.Response, LoginCodeError) {
  use encrypted_email <- result.try(
    bit_array.base64_url_decode(cookie)
    |> result.replace_error(CookieDecodeError),
  )
  use hashed_code <- result.try(
    sql.claim_login_attempts(ctx.db, encrypted_email)
    |> result.map_error(DBError),
  )
  use <- bool.guard(
    when: list.is_empty(hashed_code.rows),
    return: Error(TooManyAttempts),
  )
  let assert [row] = hashed_code.rows
    as "hmac_email is unique, no more than one row possible, 0 in guard"
  use <- bool.guard(
    when: !auth.code_matches(row.code_hash, encrypted_email, code),
    return: Error(WrongCode),
  )
  use id <- result.try(
    sql.upsert_account(ctx.db, encrypted_email) |> result.map_error(DBError),
  )
  use _ <- result.try(
    sql.delete_login_code(ctx.db, encrypted_email) |> result.map_error(DBError),
  )
  let assert [row] = id.rows
  let token = crypto.strong_random_bytes(32)
  let token_hash = auth.hash_token(token)
  use _ <- result.try(
    sql.insert_session(ctx.db, token_hash, row.id) |> result.map_error(DBError),
  )
  Ok(cookie_and_redirect(req, bit_array.base64_encode(token, False), ctx))
}

fn cookie_and_redirect(
  req: wisp.Request,
  token_hash: String,
  ctx: web.Context,
) -> wisp.Response {
  wisp.redirect(paths.to_path(paths.Account, ctx.lang))
  |> wisp.set_cookie(
    request: req,
    name: auth.login_cookie,
    value: "",
    security: wisp.Signed,
    max_age: 0,
  )
  |> wisp.set_cookie(
    request: req,
    name: auth.session_cookie,
    value: token_hash,
    security: wisp.Signed,
    max_age: auth.session_cookie_length,
  )
}

@internal
pub fn view(state: FormState, lang: i18n.Lang) -> Element(msg) {
  let input_attribs = case state {
    Fresh -> [attribute.none()]
    InvalidCode -> [
      attribute.aria_invalid("true"),
      attribute.aria_describedby("code-hint"),
    ]
    PrefillCode(code:) -> [attribute.value(code)]
  }
  element.fragment([
    html.h1([], [html.text(i18n.t(lang, i18n.CodeHeader))]),

    html.form(
      [
        attribute.action(paths.to_path(paths.LoginCode(code: option.None), lang)),
        attribute.method("post"),
        attribute.novalidate(True),
      ],
      [
        html.fieldset([], [
          html.input([
            attribute.name("password"),
            attribute.id("password"),
            attribute.required(True),
            attribute.autocomplete("one-time-code"),
            attribute.inputmode("numeric"),
            attribute.type_("password"),
            attribute.class("input-otp"),
            ..input_attribs
          ]),
          html.button([], [
            html.text(i18n.t(lang, i18n.CodeButton)),
          ]),
        ]),

        case state {
          Fresh | PrefillCode(_) -> element.none()
          InvalidCode ->
            html.small([attribute.id("code-hint")], [
              html.text(i18n.t(lang, i18n.CodeWarning)),
            ])
        },
      ],
    ),
  ])
}
