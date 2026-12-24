import app/i18n
import app/layout
import app/paths
import app/test_context
import birdie
import gleam/erlang/process
import gleam/option
import lustre/element
import lustre/element/html

pub fn layout_de_test() {
  layout.page(
    ctx: test_context.test_context(
      lang: i18n.De,
      route: option.Some(paths.Content("testseite")),
      subject: process.new_subject(),
    ),
    title: "Testseite",
    description: "Das ist ein Test",
    body: html.p([], [html.text("Inhalt")]),
  )
  |> element.to_readable_string
  |> birdie.snap(title: "layout de")
}

pub fn layout_en_test() {
  layout.page(
    ctx: test_context.test_context(
      lang: i18n.En,
      route: option.Some(paths.Content("testseite")),
      subject: process.new_subject(),
    ),
    title: "Test page",
    description: "This is a test",
    body: html.p([], [html.text("Content")]),
  )
  |> element.to_readable_string
  |> birdie.snap(title: "layout en")
}

pub fn layout_no_route_test() {
  layout.page(
    ctx: test_context.test_context(
      lang: i18n.En,
      route: option.None,
      subject: process.new_subject(),
    ),
    title: "No Route Test",
    description: "This tests that links are missing for no route",
    body: html.p([], [html.text("Content")]),
  )
  |> element.to_readable_string
  |> birdie.snap(title: "layout no route en")
}
