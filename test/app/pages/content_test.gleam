import app/i18n
import app/layout
import app/paths
import app/test_context
import birdie
import gleam/dict
import gleam/erlang/process
import gleam/option
import lustre/element

pub fn impressum_de_test() {
  let ctx =
    test_context.test_context(
      lang: i18n.De,
      route: option.Some(paths.Content("impressum")),
      subject: process.new_subject(),
    )
  let assert Ok(page) = dict.get(ctx.pages, #(ctx.lang, "impressum"))
  layout.page(
    title: page.title,
    description: page.description,
    body: page.body,
    ctx:,
  )
  |> element.to_readable_string
  |> birdie.snap(title: "impressum de")
}
