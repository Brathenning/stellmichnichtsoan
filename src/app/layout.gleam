//// The shared page shell around every view (DESIGN.md §6.1).
//// Header/footer content (search box, language switch, legal links)
//// follows in later steps.

import app/i18n.{type Lang}
import lustre/attribute
import lustre/element.{type Element}
import lustre/element/html

pub const site_name = "Stell mich nicht so an!"

/// Wraps a page's content in <html>, <head>, header and footer.
pub fn page(
  lang lang: Lang,
  title title: String,
  body body: List(Element(msg)),
) -> Element(msg) {
  html.html([attribute.lang(lang_code(lang))], [
    html.head([], [
      html.meta([attribute.charset("utf-8")]),
      html.meta([
        attribute.name("viewport"),
        attribute.content("width=device-width, initial-scale=1"),
      ]),
      html.title([], title <> " · " <> site_name),
      html.link([
        attribute.rel("stylesheet"),
        attribute.href("/static/style.css"),
      ]),
    ]),
    html.body([], [
      html.header([], [
        html.a([attribute.href(home_path(lang))], [html.text(site_name)]),
      ]),
      html.main([], body),
      html.footer([], []),
    ]),
  ])
}

fn lang_code(lang: Lang) -> String {
  case lang {
    i18n.De -> "de"
    i18n.En -> "en"
  }
}

fn home_path(lang: Lang) -> String {
  case lang {
    i18n.De -> "/"
    i18n.En -> "/en"
  }
}
