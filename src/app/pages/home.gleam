//// Home page: / and /en (DESIGN.md §6.3).

import app/country_config
import app/db
import app/i18n.{type Lang}
import app/layout
import app/sql
import app/web
import gleam/list
import gleam/option
import gleam/order
import gleam/string
import lustre/attribute
import lustre/element.{type Element}
import lustre/element/html
import pog
import wisp

pub fn view(lang: Lang, fields_areas: List(sql.ListFieldsRow)) -> Element(msg) {
  element.fragment([
    html.hgroup([], [
      html.h1([], [html.text(layout.site_name)]),
      html.p([], [html.text(i18n.t(lang, i18n.Tagline))]),
    ]),
    html.form(
      [
        attribute.action(i18n.path(lang, "/suche")),
        attribute.method("get"),
        attribute.role("search"),
      ],
      [
        html.input([
          attribute.name("q"),
          attribute.type_("search"),
          attribute.aria_label(i18n.t(lang, i18n.CompanyInputAriaLabel)),
          attribute.placeholder(i18n.t(lang, i18n.CompanyInputPlaceholder)),
        ]),
        html.button([], [
          html.text(i18n.t(lang, i18n.SearchButton)),
        ]),
      ],
    ),
    field_section(fields_areas, lang),
  ])
}

fn field_section(
  fields_areas: List(sql.ListFieldsRow),
  lang: i18n.Lang,
) -> Element(msg) {
  html.section([attribute.aria_labelledby("fields")], [
    html.h2([attribute.id("fields")], [
      html.text(i18n.t(lang, i18n.FieldHeader)),
    ]),
    element.fragment(
      fields_areas
      |> list.sort(fn(a, b) { sort_by_name(a, b, lang, area_name) })
      |> list.chunk(by: fn(row) { row.area })
      |> list.map(area_details(_, lang)),
    ),
  ])
}

fn area_details(
  fields: List(sql.ListFieldsRow),
  lang: i18n.Lang,
) -> Element(msg) {
  case fields {
    [] -> element.none()
    [first, ..] ->
      html.details([attribute.name("areas")], [
        html.summary([], [html.text(area_name(first, lang))]),
        area_description_p(first, lang),
        html.ul(
          [attribute.class("link-list"), attribute.role("list")],
          fields
            |> list.sort(fn(a, b) { sort_by_name(a, b, lang, field_name) })
            |> list.map(field_link(_, lang)),
        ),
      ])
  }
}

fn area_description_p(row: sql.ListFieldsRow, lang: Lang) -> Element(msg) {
  case area_description(row, lang) {
    option.Some(description) ->
      html.p([attribute.class("area-description")], [
        html.text(description),
      ])
    option.None -> element.none()
  }
}

fn area_description(
  first: sql.ListFieldsRow,
  lang: Lang,
) -> option.Option(String) {
  case lang {
    i18n.De -> first.area_description_de
    i18n.En -> first.area_description_en
  }
}

fn sort_by_name(
  field_a: sql.ListFieldsRow,
  field_b: sql.ListFieldsRow,
  lang: Lang,
  translate_name: fn(sql.ListFieldsRow, i18n.Lang) -> String,
) -> order.Order {
  string.compare(translate_name(field_a, lang), translate_name(field_b, lang))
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

fn area_name(field: sql.ListFieldsRow, lang: i18n.Lang) -> String {
  case lang {
    i18n.De -> field.area_name_de
    i18n.En -> field.area_name_en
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
