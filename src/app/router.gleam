import app/i18n
import app/pages/company
import app/pages/company_search
import app/pages/content
import app/pages/home
import app/pages/login
import app/web
import gleam/string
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
  req: wisp.Request,
  ctx: web.Context,
  segments: List(String),
) -> wisp.Response {
  let ctx = web.Context(..ctx, rel_path: "/" <> string.join(segments, "/"))
  case segments {
    [] -> home.handle(ctx)
    ["anmelden"] -> login.handle(req, ctx)
    ["suche"] -> company_search.handle(ctx, req)
    ["unternehmen", slug] -> company.handle(ctx, slug)
    [slug] -> content.handle(ctx, slug)
    _ -> wisp.not_found()
  }
}
