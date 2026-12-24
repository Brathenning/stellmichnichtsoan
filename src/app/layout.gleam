//// The shared page shell around every view (DESIGN.md §6.1):
//// <head> with canonical/hreflang, header with home link and language
//// switch, footer with legal links.

import app/i18n
import app/paths
import app/web
import gleam/option
import lustre/attribute
import lustre/element.{type Element}
import lustre/element/html

pub const site_name = "Stell mich nicht so an!"

/// Wraps a page's content in `<html>`, `<head>`, `header` and `footer`.
pub fn page(
  title title: String,
  description description: String,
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
      html.meta([
        attribute.name("description"),
        attribute.content(description),
      ]),
      html.title([], title <> " · " <> site_name),
      html.link([
        attribute.rel("stylesheet"),
        attribute.href("/static/vendor/pico.classless.min.css"),
      ]),
      html.link([
        attribute.rel("stylesheet"),
        attribute.href("/static/style.css"),
      ]),
      case ctx.route {
        option.Some(route) ->
          element.fragment([
            html.link([
              attribute.href(web.to_url(ctx, route, i18n.De)),
              attribute.hreflang("de"),
              attribute.rel("alternate"),
            ]),
            html.link([
              attribute.href(web.to_url(ctx, route, i18n.De)),
              attribute.rel("alternate"),
              attribute.hreflang("x-default"),
            ]),
            html.link([
              attribute.href(web.to_url(ctx, route, i18n.En)),
              attribute.hreflang("en"),
              attribute.rel("alternate"),
            ]),
            html.link([
              attribute.href(web.to_url(ctx, route, ctx.lang)),
              attribute.rel("canonical"),
            ]),
          ])
        option.None -> element.none()
      },
    ]),
    html.body([], [
      html.header([], [
        html.a([attribute.href(i18n.path(ctx.lang, "/"))], [
          html.text(site_name),
        ]),
        case ctx.route {
          option.Some(route) ->
            html.a(
              [
                attribute.href(paths.to_path(route, i18n.other_lang(ctx.lang))),
                attribute.hreflang(i18n.lang_code(i18n.other_lang(ctx.lang))),
                attribute.lang(i18n.lang_code(i18n.other_lang(ctx.lang))),
              ],
              [
                html.text(i18n.other_lang_name(ctx.lang)),
              ],
            )
          option.None -> element.none()
        },
      ]),
      html.main([], [body]),
      html.footer([], [
        html.nav([], [
          html.ul([], [
            footer_link(ctx, paths.Content("impressum"), i18n.Impressum),
            footer_link(ctx, paths.Content("datenschutz"), i18n.PrivacyPolicy),
          ]),
        ]),
      ]),
    ]),
  ])
}

fn footer_link(
  ctx: web.Context,
  path: paths.Route,
  label: i18n.Key,
) -> Element(msg) {
  html.li([], [
    html.a([attribute.href(paths.to_path(path, ctx.lang))], [
      html.text(i18n.t(ctx.lang, label)),
    ]),
  ])
}
