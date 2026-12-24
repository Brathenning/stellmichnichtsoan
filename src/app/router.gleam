import app/i18n
import app/pages/company
import app/pages/company_search
import app/pages/content
import app/pages/home
import app/pages/login
import app/pages/login_code
import app/paths
import app/web
import gleam/option
import wisp

/// Request Handler, adds middleware, session, language
/// before matching on the parsed `Route`
pub fn handle_request(req: wisp.Request, ctx: web.Context) -> wisp.Response {
  use req <- web.middleware(req, ctx)
  use ctx <- web.with_session(req, ctx)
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
  let route = paths.parse(segments, wisp.get_query(req))
  let ctx = web.Context(..ctx, route:)
  case ctx.route {
    option.Some(route) ->
      case route {
        paths.Home -> home.handle(ctx)
        paths.Login(expired:) -> login.handle(req, expired, ctx)
        paths.LoginCode(code:) -> login_code.handle(req, code, ctx)
        paths.Company(slug:) -> company.handle(ctx, slug)
        paths.CompanySearch(query:) -> company_search.handle(query, ctx)
        paths.Content(slug:) -> content.handle(ctx, slug)
        paths.Account -> todo
        paths.Field(country:, slug:) -> todo
      }
    option.None -> wisp.not_found()
  }
}
