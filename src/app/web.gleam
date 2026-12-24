//// What every request handler gets: the Context and the shared middleware
//// (DESIGN.md §5.3).

import app/auth
import app/content
import app/email
import app/i18n.{type Lang}
import app/paths
import app/sql
import gleam/bit_array
import gleam/bool
import gleam/crypto
import gleam/dict
import gleam/option.{type Option}
import gleam/result
import gleam/uri
import pog
import wisp

pub type Session {
  Session(account_id: Int, token_hash: BitArray)
}

// in Context:

/// Everything a handler needs besides the request. Built once in `main`;
/// the router sets `lang` per request. Later: database pool, config,
/// deployed commit hash.
pub type Context {
  Context(
    lang: Lang,
    static_directory: String,
    route: Option(paths.Route),
    public_url: uri.Uri,
    db: pog.Connection,
    pages: dict.Dict(#(Lang, String), content.Page),
    email_hmac_key: BitArray,
    send_email: fn(email.Email) -> Result(Nil, Nil),
    session: Option(Session),
  )
}

/// Runs around every request, before the router picks a page.
pub fn middleware(
  req: wisp.Request,
  ctx: Context,
  handle_request: fn(wisp.Request) -> wisp.Response,
) -> wisp.Response {
  let req = wisp.method_override(req)
  use <- wisp.log_request(req)
  use <- wisp.rescue_crashes
  use req <- wisp.handle_head(req)
  use req <- wisp.csrf_known_header_protection(req)
  use <- wisp.serve_static(req, under: "/static", from: ctx.static_directory)

  handle_request(req)
}

fn do_with_session(req: wisp.Request, ctx: Context) -> Result(Session, Nil) {
  use cookie_token_string <- result.try(wisp.get_cookie(
    request: req,
    name: auth.session_cookie,
    security: wisp.Signed,
  ))
  use cookie_token <- result.try(bit_array.base64_decode(cookie_token_string))
  let cookie_token_hash = auth.hash_token(cookie_token)
  use account_id <- result.try(
    sql.account_id_by_token_hash(ctx.db, cookie_token_hash)
    |> result.replace_error(Nil),
  )
  use <- bool.guard(when: account_id.count != 1, return: Error(Nil))
  let assert [row] = account_id.rows
  Ok(Session(account_id: row.account_id, token_hash: cookie_token_hash))
}

/// Adds `Some(Session)` from the `session_cookie`
/// to `Context` if the session exists, otherwise `None`
pub fn with_session(
  req: wisp.Request,
  ctx: Context,
  handle_context: fn(Context) -> wisp.Response,
) -> wisp.Response {
  let session = do_with_session(req, ctx) |> option.from_result
  let ctx = Context(..ctx, session:)
  handle_context(ctx)
}

/// Returns the absolute URL for a `Route`
pub fn to_url(ctx: Context, route: paths.Route, lang: i18n.Lang) -> String {
  uri.Uri(..ctx.public_url, path: paths.to_path(route, lang))
  |> uri.to_string()
}
