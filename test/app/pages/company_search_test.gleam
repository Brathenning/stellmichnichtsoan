import app/i18n
import app/pages/company_search.{EmptyQuery, Results}
import app/sql
import birdie
import lustre/element

pub fn company_search_results_de_test() {
  Results(
    query: "bank",
    companies: [
      sql.SearchCompaniesRow(
        slug: "oesterreichische-musterbank-ag",
        name: "Österreichische Musterbank AG",
      ),
      sql.SearchCompaniesRow(slug: "beispiel-bank", name: "Beispiel Bank"),
    ],
    rows_count: 2,
  )
  |> company_search.view(i18n.De)
  |> element.to_readable_string
  |> birdie.snap(title: "company search results de")
}

pub fn company_search_empty_query_en_test() {
  EmptyQuery
  |> company_search.view(i18n.En)
  |> element.to_readable_string
  |> birdie.snap(title: "company search empty query en")
}
