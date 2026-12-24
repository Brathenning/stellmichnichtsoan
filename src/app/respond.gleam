import app/layout
import app/web
import lustre/element.{type Element}
import wisp

/// `layout.page`-Wrapper with `200` response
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

/// `layout.page`-Wrapper with `status` response
pub fn page_with_status(
  body body: Element(msg),
  ctx ctx: web.Context,
  description description: String,
  title title: String,
  status status: Int,
) -> wisp.Response {
  wisp.html_response(
    layout.page(title: title, body: body, description: description, ctx: ctx)
      |> element.to_document_string,
    status,
  )
}
