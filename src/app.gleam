import app/content
import app/email
import app/i18n
import app/router
import app/web.{Context}
import envoy
import gleam/bit_array
import gleam/erlang/process
import gleam/option
import gleam/otp/static_supervisor as supervisor
import gleam/result
import gleam/uri
import mist
import pog
import wisp
import wisp/wisp_mist

pub fn main() {
  // --- Configuration: read everything up front, crash early if broken ---
  let assert Ok(db_url_string) = envoy.get("DATABASE_URL")
    as "DATABASE_URL is not set (did you start with `just dev`?)"
  let db_pool_name = process.new_name("db_pool")
  let assert Ok(db_config) = pog.url_config(db_pool_name, db_url_string)
    as "DATABASE_URL is not a valid Postgres URL"

  let url_string =
    envoy.get("PUBLIC_URL") |> result.unwrap("http://localhost:8000")
  let assert Ok(public_url) = url_needs_scheme_host(uri.parse(url_string))
    as "PUBLIC_URL not parsed, might be lacking scheme or host"

  let assert Ok(secret_key_base) = envoy.get("SECRET_KEY_BASE")

  let assert Ok(email_hmac_string) = envoy.get("EMAIL_HMAC_KEY")
    as "EMAIL_HMAC_KEY is not set (did you start with `just dev`?)"
  let assert Ok(email_hmac_key) = bit_array.base16_decode(email_hmac_string)
    as "EMAIL_HMAC_KEY not decodable, check .env"

  let assert Ok(priv_directory) = wisp.priv_directory("app")
  let assert Ok(pages) = content.load(priv_directory <> "/content")

  // --- Context: what every request handler gets ---
  let ctx =
    Context(
      lang: i18n.De,
      static_directory: priv_directory <> "/static",
      route: option.None,
      public_url: public_url,
      db: pog.named_connection(db_pool_name),
      pages: pages,
      email_hmac_key: email_hmac_key,
      send_email: email.log_email,
      session: option.None,
    )
  let handler = router.handle_request(_, ctx)

  // --- Processes: DB pool first, the web server depends on it ---
  let assert Ok(_) =
    supervisor.new(supervisor.RestForOne)
    |> supervisor.add(pog.supervised(db_config))
    |> supervisor.add(
      wisp_mist.handler(handler, secret_key_base)
      |> mist.new
      |> mist.port(8000)
      |> mist.supervised,
    )
    |> supervisor.start

  // The supervisor runs the children in their own processes; keep main alive.
  process.sleep_forever()
}

fn url_needs_scheme_host(result: Result(uri.Uri, Nil)) -> Result(uri.Uri, Nil) {
  result.try(result, fn(ok) {
    case ok.scheme, ok.host {
      option.Some(_), option.Some(_) -> Ok(ok)
      _, _ -> Error(Nil)
    }
  })
}
