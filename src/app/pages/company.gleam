//// Company page: Finds the company name from the slug

import app/db
import app/i18n.{type Lang}
import app/layout
import app/sql
import app/web
import lustre/element.{type Element}
import lustre/element/html
import pog
import wisp

pub fn view(_lang: Lang, company_name: String) -> Element(msg) {
  html.h1([], [html.text(company_name)])
}

pub fn handle(ctx: web.Context, slug: String) -> wisp.Response {
  case sql.company_by_slug(ctx.db, slug) {
    Ok(pog.Returned(_rows_count, [])) -> wisp.not_found()
    Ok(pog.Returned(_rows_count, [sql.CompanyBySlugRow(company_name), ..])) ->
      wisp.html_response(
        layout.page(
          title: company_name,
          body: view(ctx.lang, company_name),
          description: i18n.t(ctx.lang, i18n.CompanyDescription(company_name)),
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
