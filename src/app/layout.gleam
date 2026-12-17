//// The shared page shell around every view (DESIGN.md §6.1).
//// Header/footer content (search box, language switch, legal links)
//// follows in later steps.

import app/i18n
import app/web
import lustre/attribute
import lustre/element.{type Element}
import lustre/element/html

pub const site_name = "Stell mich nicht so an!"

// TODO(human): language switch in the header, plus canonical and hreflang
// links in <head> (DESIGN.md §6.1, §6.2, §6.9). Needs the current path.

/// Wraps a page's content in <html>, <head>, header and footer.
pub fn page(
  title title: String,
  body body: Element(msg),
  ctx ctx: web.Context,
) -> Element(msg) {
  html.html([attribute.lang(i18n.lang_code(ctx.lang))], [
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
      html.link([
        attribute.href(web.absolute_url(ctx.public_url, i18n.De, ctx.rel_path)),
        attribute.hreflang("de"),
        attribute.rel("alternate"),
      ]),
      html.link([
        attribute.href(web.absolute_url(ctx.public_url, i18n.De, ctx.rel_path)),
        attribute.rel("alternate"),
        attribute.hreflang("x-default"),
      ]),
      html.link([
        attribute.href(web.absolute_url(ctx.public_url, i18n.En, ctx.rel_path)),
        attribute.hreflang("en"),
        attribute.rel("alternate"),
      ]),
      html.link([
        attribute.href(web.absolute_url(ctx.public_url, ctx.lang, ctx.rel_path)),
        attribute.rel("canonical"),
      ]),
    ]),
    html.body([], [
      html.header([], [
        html.a([attribute.href(i18n.path(ctx.lang, "/"))], [
          html.text(site_name),
        ]),
        html.a(
          [
            attribute.href(i18n.path(i18n.other_lang(ctx.lang), ctx.rel_path)),
            attribute.hreflang(i18n.lang_code(i18n.other_lang(ctx.lang))),
            attribute.lang(i18n.lang_code(i18n.other_lang(ctx.lang))),
          ],
          [
            html.text(i18n.other_lang_name(ctx.lang)),
          ],
        ),
      ]),
      html.main([], [body]),
      html.footer([], []),
    ]),
  ])
}
