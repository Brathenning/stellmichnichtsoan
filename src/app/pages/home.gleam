//// Home page: / and /en (DESIGN.md §6.3).

import app/country_config
import app/db
import app/i18n.{type Lang}
import app/layout
import app/sql
import app/web
import gleam/list
import gleam/order
import gleam/string
import lustre/attribute
import lustre/element.{type Element}
import lustre/element/html
import pog
import wisp

pub fn view(lang: Lang, fields: List(sql.ListFieldsRow)) -> Element(msg) {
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
    field_nav(fields, lang),
  ])
}

fn field_nav(fields: List(sql.ListFieldsRow), lang: i18n.Lang) -> Element(msg) {
  html.nav([attribute.aria_label(i18n.t(lang, i18n.FieldNavAriaLabel))], [
    html.ul(
      [attribute.class("link-list")],
      fields
        |> list.sort(fn(a, b) { sort_by_name(a, b, lang) })
        |> list.map(field_link(_, lang)),
    ),
  ])
}

fn sort_by_name(
  field_a: sql.ListFieldsRow,
  field_b: sql.ListFieldsRow,
  lang: Lang,
) -> order.Order {
  string.compare(field_name(field_a, lang), field_name(field_b, lang))
}

fn field_link(field: sql.ListFieldsRow, lang: i18n.Lang) -> Element(msg) {
  html.li([], [
    html.a(
      [
        attribute.href(i18n.path(
          lang,
          "/"
            <> country_config.to_string(country_config.AT)
            <> "/branchen/"
            <> field.slug,
        )),
      ],
      [
        html.text(field_name(field, lang)),
      ],
    ),
  ])
}

fn field_name(field: sql.ListFieldsRow, lang: i18n.Lang) -> String {
  case lang {
    i18n.De -> field.name_de
    i18n.En -> field.name_en
  }
}

pub fn handle(ctx: web.Context) -> wisp.Response {
  case sql.list_fields(ctx.db) {
    Ok(pog.Returned(_rows_count, fields)) ->
      wisp.html_response(
        layout.page(
          title: i18n.t(ctx.lang, i18n.Tagline),
          body: view(ctx.lang, fields),
          description: i18n.t(ctx.lang, i18n.HomeDescription),
          ctx: ctx,
        )
          |> element.to_document_string,
        200,
      )
    Error(e) -> {
      wisp.log_error(db.describe_error(e))
      wisp.internal_server_error()
    }
  }
}
