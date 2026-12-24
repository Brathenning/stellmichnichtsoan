//// Route tests: fake requests go straight to the router, no server needed.

import app/email
import app/i18n
import app/router
import app/test_context
import app/test_db
import app/web
import gleam/erlang/process
import gleam/http
import gleam/option
import gleam/string
import pog
import wisp/simulate

fn get(path: String, db: pog.Connection) {
  let ctx =
    web.Context(
      ..test_context.test_context(
        route: option.None,
        lang: i18n.De,
        subject: process.new_subject(),
      ),
      db: db,
    )
  router.handle_request(simulate.request(http.Get, path), ctx)
}

fn post_with_subject(
  path: String,
  db: pog.Connection,
  subject: process.Subject(email.Email),
  adress: String,
) {
  let ctx =
    web.Context(
      ..test_context.test_context(
        route: option.None,
        lang: i18n.De,
        subject: subject,
      ),
      db: db,
    )
  router.handle_request(
    simulate.form_body(simulate.request(http.Post, path), [#("email", adress)]),
    ctx,
  )
}

pub fn home_is_german_test() {
  use db <- test_db.with_db
  let response = get("/", db)
  assert response.status == 200
  assert string.contains(simulate.read_body(response), "lang=\"de\"")
}

pub fn home_is_english_under_en_test() {
  use db <- test_db.with_db
  let response = get("/en", db)
  assert response.status == 200
  assert string.contains(simulate.read_body(response), "lang=\"en\"")
}

pub fn trailing_slash_is_the_same_page_test() {
  use db <- test_db.with_db
  assert get("/en/", db).status == 200
}

pub fn unknown_path_is_404_test() {
  use db <- test_db.with_db
  assert get("/gibts-nicht", db).status == 404
  assert get("/en/gibts-nicht", db).status == 404
}

/// "en" is only a language prefix at the start of the path.
pub fn en_elsewhere_is_not_a_prefix_test() {
  use db <- test_db.with_db
  assert get("/gibts-nicht/en", db).status == 404
}

pub fn static_files_are_served_test() {
  use db <- test_db.with_db
  let response = get("/static/style.css", db)
  assert response.status == 200
}

pub fn slug_de_test() {
  use db <- test_db.with_db
  assert get("/impressum", db).status == 200
}

pub fn slug_en_test() {
  use db <- test_db.with_db
  assert get("/en/datenschutz", db).status == 200
}

// --- Company page (needs the test database, see test_db.gleam) ---
pub fn approved_company_test() {
  let company_name = "Test Bestätigt GmbH"
  use db <- test_db.with_db
  insert_company(db, "test-bestaetigt-gmbh", company_name, True)
  let response = get("/unternehmen/test-bestaetigt-gmbh", db)
  assert response.status == 200
  assert string.contains(simulate.read_body(response), company_name)
}

pub fn unapproved_company_test() {
  use db <- test_db.with_db
  insert_company(db, "test-unbestaetigt-gmbh", "Test Unbestätigt GmbH", False)
  assert get("/unternehmen/test-unbestaetigt-gmbh", db).status == 404
}

pub fn unknown_slug_company_test() {
  use db <- test_db.with_db
  assert get("/unternehmen/gibts-nicht", db).status == 404
}

/// The result link, not just the name: the page echoes the query back into
/// the search field, so the name alone would also match with zero hits.
const musterbank_link = "href=\"/unternehmen/musterbank\""

pub fn company_search_exact_test() {
  use db <- test_db.with_db
  insert_company(db, "musterbank", "Österreichische Musterbank AG", True)
  let response = get("/suche?q=musterbank", db)
  assert response.status == 200
  assert string.contains(simulate.read_body(response), musterbank_link)
}

pub fn company_search_umlaut_test() {
  use db <- test_db.with_db
  insert_company(db, "musterbank", "Österreichische Musterbank AG", True)
  let response = get("/suche?q=osterreich", db)
  assert response.status == 200
  assert string.contains(simulate.read_body(response), musterbank_link)
}

pub fn company_search_typo_test() {
  use db <- test_db.with_db
  insert_company(db, "musterbank", "Österreichische Musterbank AG", True)
  let response = get("/suche?q=Musterbnak", db)
  assert response.status == 200
  assert string.contains(simulate.read_body(response), musterbank_link)
}

pub fn company_search_unapproved_test() {
  use db <- test_db.with_db
  insert_company(db, "musterbank", "Österreichische Musterbank AG", False)
  let response = get("/suche?q=Musterbnak", db)
  assert response.status == 200
  assert !string.contains(simulate.read_body(response), musterbank_link)
}

pub fn company_search_too_long_test() {
  use db <- test_db.with_db
  let search = string.repeat("a", 101)
  insert_company(db, "musterbank", "Österreichische Musterbank AG", True)
  let response = get("/suche?q=" <> search, db)
  assert response.status == 200
  assert string.contains(
    simulate.read_body(response),
    "Der Suchbegriff ist zu lang",
  )
}

pub fn get_email_and_redirect_test() {
  let adress = "test@examlpe.test"
  use db <- test_db.with_db
  let subject = process.new_subject()
  let response = post_with_subject("/anmelden", db, subject, adress)
  assert response.status == 303
  assert string.contains(simulate.read_body(response), "/anmelden/code")
  let assert Ok(email) = process.receive(subject, 100)
  assert adress == email.to
}

pub fn email_no_at_test() {
  let adressnoat = "testexamlpe.test"
  use db <- test_db.with_db
  let subject = process.new_subject()
  let response = post_with_subject("/anmelden", db, subject, adressnoat)
  assert response.status == 422
  assert string.contains(simulate.read_body(response), adressnoat)
}

pub fn email_just_at_test() {
  let adressnoat = "@ "
  use db <- test_db.with_db
  let subject = process.new_subject()
  let response = post_with_subject("/anmelden", db, subject, adressnoat)
  assert response.status == 422
  assert string.contains(simulate.read_body(response), adressnoat)
}

pub fn email_at_beginning_test() {
  let adressnoat = " @example"
  use db <- test_db.with_db
  let subject = process.new_subject()
  let response = post_with_subject("/anmelden", db, subject, adressnoat)
  assert response.status == 422
  assert string.contains(simulate.read_body(response), adressnoat)
}

pub fn email_at_end_test() {
  let adressnoat = "example@"
  use db <- test_db.with_db
  let subject = process.new_subject()
  let response = post_with_subject("/anmelden", db, subject, adressnoat)
  assert response.status == 422
  assert string.contains(simulate.read_body(response), adressnoat)
}

pub fn email_too_long_test() {
  let adresstoolong = string.repeat("test", 200) <> "@examlpe.test"
  use db <- test_db.with_db
  let subject = process.new_subject()
  let response = post_with_subject("/anmelden", db, subject, adresstoolong)
  assert response.status == 422
  assert string.contains(simulate.read_body(response), adresstoolong)
}

pub fn email_form_get_test() {
  use db <- test_db.with_db
  let response = get("/anmelden", db)
  assert response.status == 200
}

pub fn insert_company(
  db_connection db: pog.Connection,
  slug slug: String,
  name name: String,
  approved approved: Bool,
) -> Nil {
  let assert Ok(_) =
    pog.query(
      "insert into companies (slug, name, approved) values 
  ($1, $2, $3)",
    )
    |> pog.parameter(pog.text(slug))
    |> pog.parameter(pog.text(name))
    |> pog.parameter(pog.bool(approved))
    |> pog.execute(db)
  Nil
}
