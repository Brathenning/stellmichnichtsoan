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
      html.p([], [html.text(i18n.t(lang, i18n.Tagline))]),
    ]),
    html.form(
      [attribute.action(i18n.path(lang, "/suche")), attribute.method("get")],
      [
        html.input([
          attribute.name("q"),
          attribute.type_("search"),
          attribute.aria_label(i18n.t(lang, i18n.CompanyInputAriaLabel)),
          attribute.placeholder(i18n.t(lang, i18n.CompanyInputPlaceholder)),
        ]),
        html.button([], [html.text(i18n.t(lang, i18n.SearchButton))]),
      ],
    ),
  ])
}

pub fn handle(ctx: web.Context) -> wisp.Response {
  wisp.html_response(
    layout.page(
      title: i18n.t(ctx.lang, i18n.Tagline),
      body: view(ctx.lang),
      description: i18n.t(ctx.lang, i18n.HomeDescription),
      ctx: ctx,
    )
      |> element.to_document_string,
    200,
  )
}
