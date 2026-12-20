import app/layout
import app/web
import lustre/element.{type Element}
import wisp

pub fn page(
  body body: Element(msg),
  ctx ctx: web.Context,
  description description: String,
  title title: String,
) -> wisp.Response {
  wisp.html_response(
    layout.page(title: title, body: body, description: description, ctx: ctx)
      |> element.to_document_string,
    200,
  )
}
