//// Home page: / and /en (DESIGN.md §6.3).

import app/i18n.{type Lang}
import app/layout
import app/web
import lustre/attribute
import lustre/element.{type Element}
import lustre/element/html
import wisp

pub fn view(lang: Lang) -> Element(msg) {
  element.fragment([
    html.hgroup([], [
      html.h1([], [html.text(layout.site_name)]),
      html.p([], [html.text(i18n.tagline(lang))]),
    ]),
    html.form(
      [attribute.action(i18n.path(lang, "/suche")), attribute.method("get")],
      [
        html.input([
          attribute.name("q"),
          attribute.type_("search"),
          attribute.aria_label(i18n.input_aria_label(lang)),
          attribute.placeholder(i18n.input_placeholder(lang)),
        ]),
        html.button([], [html.text(i18n.search_button(lang))]),
      ],
    ),
  ])
}

pub fn handle(ctx: web.Context) -> wisp.Response {
  wisp.html_response(
    layout.page(ctx.lang, i18n.homepage_title(ctx.lang), view(ctx.lang))
      |> element.to_document_string,
    200,
  )
}
