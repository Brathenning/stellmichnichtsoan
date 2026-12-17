import app/i18n
import app/layout
import birdie
import lustre/element
import lustre/element/html

pub fn layout_de_test() {
  layout.page(
    lang: i18n.De,
    title: "Testseite",
    body: html.p([], [html.text("Inhalt")]),
  )
  |> element.to_readable_string
  |> birdie.snap(title: "layout de")
}

pub fn layout_en_test() {
  layout.page(
    lang: i18n.En,
    title: "Test page",
    body: html.p([], [html.text("Content")]),
  )
  |> element.to_readable_string
  |> birdie.snap(title: "layout en")
}
