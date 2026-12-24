import app/content
import app/email
import app/i18n
import app/paths
import app/web
import gleam/erlang/process
import gleam/option
import gleam/uri
import pog

pub const email_hmac_key = <<23, 124, 93, 233>>

pub fn test_context(
  lang lang: i18n.Lang,
  route route: option.Option(paths.Route),
  subject subject: process.Subject(email.Email),
) -> web.Context {
  let assert Ok(public_url) = uri.parse("https://example.test")
  let assert Ok(pages) = content.load("priv/content")
  web.Context(
    lang:,
    static_directory: "priv/static",
    route:,
    public_url:,
    pages:,
    db: pog.named_connection(process.new_name("test_db")),
    email_hmac_key:,
    send_email: fn(email) { Ok(process.send(subject, email)) },
    session: option.None,
  )
}
