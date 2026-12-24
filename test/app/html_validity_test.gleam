//// Writes the full HTML of every public page (as the router returns it,
//// layout included) to build/html_check/. `just test` then validates those
//// files with the Nu Html Checker (`just html-check`), which fails on any
//// HTML error the browser would silently repair.

import app/auth
import app/i18n
import app/router
import app/router_test
import app/test_context
import app/test_db
import app/web
import filepath
import gleam/bit_array
import gleam/dict
import gleam/erlang/process
import gleam/http
import gleam/list
import gleam/option
import gleam/string
import simplifile
import wisp
import wisp/simulate

/// Relative to the project root, where `gleam test` runs.
const output_directory: String = "build/html_check"

const home_path_list: List(String) = ["/", "/en/"]

pub fn html_validity_test() -> Nil {
  let _ = simplifile.delete(output_directory)
  let assert Ok(_) = simplifile.create_directory_all(output_directory)
  use db <- test_db.with_db
  let ctx =
    web.Context(
      ..test_context.test_context(
        route: option.None,
        lang: i18n.De,
        subject: process.new_subject(),
      ),
      db: db,
    )
  let path_list =
    dict.keys(ctx.pages)
    |> list.map(fn(key) { i18n.path(key.0, "/" <> key.1) })
    |> list.append(home_path_list)
  let company_slug = "test-firma"
  router_test.insert_company(db, company_slug, "Test Firma", True)
  let path_list = [
    "/en/unternehmen/" <> company_slug,
    "/unternehmen/" <> company_slug,
    // Every state of the search page: none, results, no hits, empty, too long.
    "/suche",
    "/suche?q=firma",
    "/en/suche?q=gibtsnicht",
    "/suche?q=",
    "/suche?q=" <> string.repeat("a", 101),
    "/anmelden",
    "/anmelden/code",
    "/anmelden?abgelaufen",
    "/anmelden/code?code=123456",
    ..path_list
  ]
  list.each(path_list, fn(path) { write_body(get_body(path, ctx), path) })
}

fn get_body(path: String, ctx: web.Context) -> String {
  // As after the email step: the signed cookie the code page needs. Sent on
  // every request, like a browser would; all other pages ignore it.
  let login_cookie_value =
    auth.email_hmac(ctx.email_hmac_key, "test@example.test")
    |> bit_array.base64_url_encode(False)
  let request =
    simulate.request(http.Get, path)
    |> simulate.cookie(auth.login_cookie, login_cookie_value, wisp.Signed)
  let response = router.handle_request(request, ctx)
  assert response.status == 200 as { "No 200 at " <> path }
  simulate.read_body(response)
}

fn write_body(body: String, path: String) -> Nil {
  let file_name = case list.contains(home_path_list, path) {
    True -> path <> "homepage"
    False -> path
  }
  let file_name =
    file_name
    |> string.replace(each: "/", with: "_")
    |> string.replace(each: "?", with: "_")
    |> string.replace(each: "=", with: "-")
    |> string.drop_start(1)
    // Long queries (the too-long search) would make very long file names.
    |> string.slice(at_index: 0, length: 40)
  let assert Ok(_) =
    simplifile.write(
      to: filepath.join(output_directory, file_name <> ".html"),
      contents: body,
    )
  Nil
}
