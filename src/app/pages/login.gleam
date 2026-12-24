//// The login page: 
//// `Get`: an email-form
//// `Post`: the email gets send with a code
//// and the user gets redirected to login_code

import app/auth
import app/db
import app/email
import app/i18n
import app/paths
import app/respond
import app/sql
import app/web
import gleam/bit_array
import gleam/bool
import gleam/http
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
pub type EmailInput {
  Missing
  Invalid(email: String)
  Valid(email: String)
}

@internal
pub type LoginRequestError {
  DBError(pog.QueryError)
  EmailError
}

@internal
pub type FormState {
  Fresh
  InvalidEmail(email: String)
  Expired
}

pub fn handle(req: wisp.Request, expired, ctx: web.Context) -> wisp.Response {
  case req.method, expired {
    http.Get, True -> form_page(ctx, Expired)
    http.Get, False -> form_page(ctx, Fresh)
    http.Post, _ -> handle_post(req, ctx)
    _, _ -> wisp.method_not_allowed([http.Get, http.Post])
  }
}

fn form_page(ctx: web.Context, state: FormState) -> wisp.Response {
  let status = case state {
    Fresh | Expired -> 200
    InvalidEmail(_) -> 422
  }
  respond.page_with_status(
    title: i18n.t(ctx.lang, i18n.LoginTitle),
    description: i18n.t(ctx.lang, i18n.LoginDescription),
    ctx: ctx,
    body: view(state, ctx.lang),
    status: status,
  )
}

fn handle_post(req: wisp.Request, ctx: web.Context) -> wisp.Response {
  use form <- wisp.require_form(req)
  let state = case list.key_find(form.values, "email") {
    Error(_) -> Missing
    Ok(email) -> {
      case
        string.split(auth.normalize_email(email), "@"),
        string.length(email) < 255
      {
        [a, b], True if a != "" && b != "" -> Valid(email)
        _, _ -> Invalid(email)
      }
    }
  }
  case state {
    Missing -> wisp.bad_request("")
    Invalid(email:) -> form_page(ctx, InvalidEmail(email))
    Valid(email:) -> handle_email(req, email, ctx)
  }
}

fn handle_email(
  req: wisp.Request,
  email: String,
  ctx: web.Context,
) -> wisp.Response {
  let encrypted_mail = auth.email_hmac(ctx.email_hmac_key, email)
  case do_handle_email(email, encrypted_mail, ctx) {
    Ok(_) -> cookie_and_redirect(req, encrypted_mail, ctx)
    Error(DBError(e)) -> {
      wisp.log_error(db.describe_error(e))
      wisp.internal_server_error()
    }
    Error(EmailError) -> {
      wisp.log_error("Email didn't send")
      wisp.internal_server_error()
    }
  }
}

fn do_handle_email(
  email: String,
  encrypted_mail: BitArray,
  ctx: web.Context,
) -> Result(Nil, LoginRequestError) {
  use request_amount <- result.try(
    sql.count_login_requests(ctx.db, encrypted_mail)
    |> result.map_error(DBError),
  )
  let assert [row] = request_amount.rows
    as "count(*) without group by returns exactly one row"
  use <- bool.guard(when: limit_reached(row), return: Ok(Nil))
  use _ <- result.try(
    sql.insert_login_requests(ctx.db, encrypted_mail)
    |> result.map_error(DBError),
  )
  let code = auth.generate_code()
  use _ <- result.try(
    auth.hash_code(ctx.email_hmac_key, code)
    |> sql.upsert_login_code(ctx.db, encrypted_mail, _)
    |> result.map_error(DBError),
  )
  ctx.send_email(email.Email(
    to: email,
    subject: i18n.t(ctx.lang, i18n.LoginEmailSubject),
    body: i18n.t(ctx.lang, i18n.LoginEmailBody(code)),
  ))
  |> result.replace_error(EmailError)
}

fn limit_reached(request_amount: sql.CountLoginRequestsRow) -> Bool {
  request_amount.requests_in_15_minutes >= 3
  || request_amount.requests_in_day >= 10
}

fn cookie_and_redirect(
  req: wisp.Request,
  encrypted_email: BitArray,
  ctx: web.Context,
) -> wisp.Response {
  wisp.redirect(paths.to_path(paths.LoginCode(option.None), ctx.lang))
  |> wisp.set_cookie(
    request: req,
    name: auth.login_cookie,
    value: bit_array.base64_url_encode(encrypted_email, False),
    security: wisp.Signed,
    max_age: 600,
  )
}

@internal
pub fn view(state: FormState, lang: i18n.Lang) -> Element(msg) {
  let h1 = html.h1([], [html.text(i18n.t(lang, i18n.LoginHeader))])
  let input_attribs = case state {
    Fresh | Expired -> [attribute.none()]
    InvalidEmail(email:) -> [
      attribute.value(email),
      attribute.aria_invalid("true"),
      attribute.aria_describedby("email-hint"),
    ]
  }
  element.fragment([
    case state {
      Fresh | InvalidEmail(_) -> h1
      Expired -> expired_warning_wrapper(h1, lang)
    },

    html.form(
      [
        attribute.action(paths.to_path(paths.Login(False), lang)),
        attribute.method("post"),
        attribute.novalidate(True),
      ],
      [
        html.label([attribute.for("email")], [
          html.text(i18n.t(lang, i18n.EmailInputLabel)),
        ]),
        html.fieldset([], [
          html.input([
            attribute.name("email"),
            attribute.id("email"),
            attribute.required(True),
            attribute.autocomplete("email"),
            attribute.type_("email"),
            ..input_attribs
          ]),
          html.button([], [
            html.text(i18n.t(lang, i18n.EmailButton)),
          ]),
        ]),

        case state {
          Fresh | Expired -> element.none()
          InvalidEmail(_) ->
            html.small([attribute.id("email-hint")], [
              html.text(i18n.t(lang, i18n.EmailWarning)),
            ])
        },
      ],
    ),
  ])
}

fn expired_warning_wrapper(h1: Element(msg), lang: i18n.Lang) -> Element(msg) {
  html.hgroup([], [
    h1,
    html.p([], [html.text(i18n.t(lang, i18n.LoginCodeExpired))]),
  ])
}
