import app/content
import app/layout
import app/web
import gleam/dict
import lustre/element
import wisp

pub fn handle(ctx: web.Context, slug: String) -> wisp.Response {
  case dict.get(ctx.pages, #(ctx.lang, slug)) {
    Ok(page) ->
      wisp.html_response(
        view(page, ctx)
          |> element.to_document_string,
        200,
      )
    Error(_) -> wisp.not_found()
  }
}

pub fn view(page: content.Page, ctx: web.Context) -> element.Element(Nil) {
  layout.page(
    title: page.title,
    body: page.body,
    description: page.description,
    ctx:,
  )
}
