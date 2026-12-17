import app/i18n
import app/web
import wisp

pub fn handle_request(req: wisp.Request, ctx: web.Context) -> wisp.Response {
  use req <- web.middleware(req, ctx)
  case wisp.path_segments(req) {
    ["en", ..rest] ->
      handle_localized(req, web.Context(..ctx, lang: i18n.En), rest)
    rest -> handle_localized(req, ctx, rest)
  }
}

fn handle_localized(
  _req: wisp.Request,
  ctx: web.Context,
  segments: List(String),
) -> wisp.Response {
  case segments {
    [] -> handle_homepage(ctx)
    _ -> wisp.not_found()
  }
}

fn handle_homepage(ctx: web.Context) -> wisp.Response {
  case ctx.lang {
    i18n.De -> wisp.html_response("Hallo", 200)
    i18n.En -> wisp.html_response("Hello", 200)
  }
}
