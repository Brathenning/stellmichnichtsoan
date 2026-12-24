import app/db
import app/i18n
import app/paths
import app/respond
import app/sql
import app/web
import gleam/list
import gleam/option
import gleam/result
import gleam/string
import lustre/attribute
import lustre/element.{type Element}
import lustre/element/html
import wisp

pub type Search {
  NoQuery
  EmptyQuery
  TooLong(query: String)
  Results(
    query: String,
    companies: List(sql.SearchCompaniesRow),
    rows_count: Int,
  )
}

pub fn handle(query: option.Option(String), ctx: web.Context) -> wisp.Response {
  let search = case option.map(query, string.trim) {
    option.Some("") -> Ok(EmptyQuery)
    option.None -> Ok(NoQuery)
    option.Some(q) ->
      case string.length(q) > 100 {
        True -> Ok(TooLong(q))
        False ->
          sql.search_companies(ctx.db, q)
          |> result.map(fn(search_result) {
            Results(
              query: q,
              companies: search_result.rows,
              rows_count: search_result.count,
            )
          })
      }
  }
  case search {
    Ok(search) ->
      respond.page(
        title: title(search, ctx.lang),
        description: description(search, ctx.lang),
        body: view(search, ctx.lang),
        ctx: ctx,
      )
    Error(e) -> {
      wisp.log_error(db.describe_error(e))
      wisp.internal_server_error()
    }
  }
}

fn title(search: Search, lang: i18n.Lang) -> String {
  case search {
    NoQuery | EmptyQuery -> i18n.t(lang, i18n.SearchTitle)
    Results(query:, ..) | TooLong(query:) ->
      i18n.t(lang, i18n.SearchResultTitle(query:))
  }
}

fn description(search: Search, lang: i18n.Lang) -> String {
  case search {
    NoQuery | EmptyQuery -> i18n.t(lang, i18n.SearchDesc)
    Results(query:, ..) | TooLong(query:) ->
      i18n.t(lang, i18n.SearchResultDesc(query:))
  }
}

@internal
pub fn view(search: Search, lang: i18n.Lang) -> Element(msg) {
  element.fragment([
    html.h1([], [html.text(title(search, lang))]),

    html.form(
      [
        attribute.action(paths.to_path(paths.CompanySearch(option.None), lang)),
        attribute.method("get"),
        attribute.role("search"),
      ],
      [
        html.input([
          attribute.name("q"),
          attribute.type_("search"),
          attribute.aria_label(i18n.t(lang, i18n.CompanyInputAriaLabel)),
          attribute.placeholder(i18n.t(lang, i18n.CompanyInputPlaceholder)),
          case search {
            Results(query:, ..) | TooLong(query:) -> attribute.value(query)
            NoQuery | EmptyQuery -> attribute.none()
          },
          case search {
            Results(..) | NoQuery -> attribute.none()
            EmptyQuery | TooLong(_) -> attribute.aria_invalid("true")
          },
          case search {
            Results(..) | NoQuery -> attribute.none()
            EmptyQuery | TooLong(_) -> attribute.aria_describedby("search-hint")
          },
        ]),
        html.button([], [
          html.text(i18n.t(lang, i18n.SearchButton)),
        ]),
      ],
    ),

    case search {
      Results(..) | NoQuery -> element.none()
      EmptyQuery ->
        html.small([attribute.id("search-hint")], [
          html.text(i18n.t(lang, i18n.SearchWarningEmptyQuery)),
        ])
      TooLong(_) ->
        html.small([attribute.id("search-hint")], [
          html.text(i18n.t(lang, i18n.SearchWarningTooLong)),
        ])
    },
    case search {
      NoQuery | TooLong(_) | EmptyQuery -> element.none()
      Results(query:, rows_count:, companies:) ->
        companies_section(query, companies, rows_count, lang)
    },
  ])
}

fn companies_section(
  query: String,
  companies: List(sql.SearchCompaniesRow),
  rows_count: Int,
  lang: i18n.Lang,
) -> Element(msg) {
  html.section([attribute.aria_labelledby("results-header")], [
    html.h2([attribute.id("results-header")], [
      html.text(i18n.t(lang, i18n.SearchResultHeader(rows_count, query))),
    ]),
    case rows_count {
      0 -> html.p([], [html.text(i18n.t(lang, i18n.NoCompaniesFound))])
      _ ->
        html.ol(
          [attribute.class("link-list"), attribute.role("list")],
          companies |> list.map(company_li(_, lang)),
        )
    },
  ])
}

fn company_li(
  company: sql.SearchCompaniesRow,
  lang: i18n.Lang,
) -> Element(msg) {
  html.li([], [
    html.a([attribute.href(paths.to_path(paths.Company(company.slug), lang))], [
      html.text(company.name),
    ]),
  ])
}
