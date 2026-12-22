//// What every request handler gets: the Context and the shared middleware
//// (DESIGN.md §5.3).

import app/content
import app/email
import app/i18n.{type Lang}
import gleam/dict
import gleam/uri
import pog
import wisp

/// Everything a handler needs besides the request. Built once in `main`;
/// the router sets `lang` per request. Later: database pool, config,
/// deployed commit hash.
pub type Context {
  Context(
    lang: Lang,
    static_directory: String,
    rel_path: String,
    public_url: uri.Uri,
    db: pog.Connection,
    pages: dict.Dict(#(Lang, String), content.Page),
    email_hmac_key: BitArray,
    send_email: fn(email.Email) -> Result(Nil, Nil),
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

pub fn absolute_url(
  public_url: uri.Uri,
  lang: Lang,
  rel_path: String,
) -> String {
  uri.Uri(..public_url, path: i18n.path(lang, rel_path))
  |> uri.to_string()
}
