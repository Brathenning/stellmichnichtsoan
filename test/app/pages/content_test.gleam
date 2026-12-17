import app/i18n
import app/pages/content
import gleam/dict
import gleam/list
import gleam/string
import lustre/element

/// The content pages from DESIGN.md §6.8 (slugs are the same in both languages).
const slugs = [
  "impressum", "datenschutz", "so-funktionierts", "fuer-unternehmen",
  "richtlinien",
]

pub fn every_page_exists_in_both_languages_test() {
  let assert Ok(pages) = content.load("priv/content")
  list.each(slugs, fn(slug) {
    assert dict.has_key(pages, #(i18n.De, slug))
    assert dict.has_key(pages, #(i18n.En, slug))
  })
}

pub fn frontmatter_is_parsed_test() {
  let assert Ok(pages) = content.load("priv/content")
  let assert Ok(page) = dict.get(pages, #(i18n.De, "impressum"))
  assert page.title == "Impressum"
  assert string.starts_with(page.description, "Offenlegung")
}

pub fn markdown_is_rendered_without_frontmatter_test() {
  let assert Ok(pages) = content.load("priv/content")
  let assert Ok(page) = dict.get(pages, #(i18n.En, "datenschutz"))
  let html = element.to_string(page.body)
  assert string.contains(html, "<h1>Privacy policy</h1>")
  assert !string.contains(html, "title:")
}

pub fn missing_directory_is_an_error_test() {
  let assert Error(_) = content.load("priv/does-not-exist")
}
