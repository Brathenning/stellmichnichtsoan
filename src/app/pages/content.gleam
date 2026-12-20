import app/respond
import app/web
import gleam/dict
import wisp

pub fn handle(ctx: web.Context, slug: String) -> wisp.Response {
  case dict.get(ctx.pages, #(ctx.lang, slug)) {
    Ok(page) ->
      respond.page(
        title: page.title,
        body: page.body,
        description: page.description,
        ctx:,
      )
    Error(_) -> wisp.not_found()
  }
}
