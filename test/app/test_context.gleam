import app/content
import app/i18n
import app/web
import gleam/erlang/process
import gleam/uri
import pog

pub fn test_context(
  lang lang: i18n.Lang,
  rel_path rel_path: String,
) -> web.Context {
  let assert Ok(url) = uri.parse("https://example.test")
  let assert Ok(pages) = content.load("priv/content")
  web.Context(
    lang: lang,
    static_directory: "priv/static",
    rel_path: rel_path,
    public_url: url,
    pages: pages,
    db: pog.named_connection(process.new_name("test_db")),
  )
}
