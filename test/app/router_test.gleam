//// Route tests: fake requests go straight to the router, no server needed.

import app/i18n
import app/router
import app/test_context
import gleam/http
import gleam/string
import wisp/simulate

fn get(path: String) {
  let ctx = test_context.test_context(rel_path: "/", lang: i18n.De)
  router.handle_request(simulate.request(http.Get, path), ctx)
}

pub fn home_is_german_test() {
  let response = get("/")
  assert response.status == 200
  assert string.contains(simulate.read_body(response), "lang=\"de\"")
}

pub fn home_is_english_under_en_test() {
  let response = get("/en")
  assert response.status == 200
  assert string.contains(simulate.read_body(response), "lang=\"en\"")
}

pub fn trailing_slash_is_the_same_page_test() {
  assert get("/en/").status == 200
}

pub fn unknown_path_is_404_test() {
  assert get("/gibts-nicht").status == 404
  assert get("/en/gibts-nicht").status == 404
}

/// "en" is only a language prefix at the start of the path.
pub fn en_elsewhere_is_not_a_prefix_test() {
  assert get("/gibts-nicht/en").status == 404
}

pub fn static_files_are_served_test() {
  let response = get("/static/style.css")
  assert response.status == 200
}

pub fn slug_de_test() {
  assert get("/impressum").status == 200
}

pub fn slug_en_test() {
  assert get("/en/datenschutz").status == 200
}
