//// Writes the full HTML of every public page (as the router returns it,
//// layout included) to build/html_check/. `just test` then validates those
//// files with the Nu Html Checker (`just html-check`), which fails on any
//// HTML error the browser would silently repair.

import app/i18n
import app/router
import app/router_test
import app/test_context
import app/test_db
import app/web
import filepath
import gleam/dict
import gleam/http
import gleam/list
import gleam/string
import simplifile
import wisp/simulate

/// Relative to the project root, where `gleam test` runs.
const output_directory: String = "build/html_check"

const manual_path_list: List(String) = ["/", "/en/"]

pub fn html_validity_test() -> Nil {
  let _ = simplifile.delete(output_directory)
  let assert Ok(_) = simplifile.create_directory_all(output_directory)
  use db <- test_db.with_db
  let ctx =
    web.Context(
      ..test_context.test_context(rel_path: "/", lang: i18n.De),
      db: db,
    )
  let path_list =
    list.append(
      dict.keys(ctx.pages)
        |> list.map(fn(key) { i18n.path(key.0, "/" <> key.1) }),
      manual_path_list,
    )
  let company_slug = "test-firma"
  router_test.insert_company(db, company_slug, "Test Firma", True)
  let path_list = [
    "/en/unternehmen/" <> company_slug,
    "/unternehmen/" <> company_slug,
    ..path_list
  ]
  list.each(path_list, fn(path) { write_body(get_body(path, ctx), path) })
}

fn get_body(path: String, ctx: web.Context) -> String {
  let response = router.handle_request(simulate.request(http.Get, path), ctx)
  assert response.status == 200 as { "No 200 at " <> path }
  simulate.read_body(response)
}

fn write_body(body: String, path: String) -> Nil {
  let file_name = case list.contains(manual_path_list, path) {
    True -> path <> "homepage"
    False -> path
  }
  let file_name =
    string.replace(in: file_name, each: "/", with: "_")
    |> string.drop_start(1)
  let assert Ok(_) =
    simplifile.write(
      to: filepath.join(output_directory, file_name <> ".html"),
      contents: body,
    )
  Nil
}
