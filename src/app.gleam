import app/i18n
import app/router
import app/web.{Context}
import envoy
import gleam/erlang/process
import gleam/option
import gleam/result
import gleam/uri
import mist
import wisp
import wisp/wisp_mist

pub fn main() {
  // Here we generate a secret key, but in a real application you would want to
  // load this from somewhere so that it is not regenerated on every restart.
  let secret_key_base = wisp.random_string(64)

  let url_string =
    envoy.get("PUBLIC_URL") |> result.unwrap("http://localhost:8000")
  let assert Ok(public_url) = url_needs_scheme_host(uri.parse(url_string))
  // A context is constructed holding the static directory path.
  let ctx =
    Context(
      lang: i18n.De,
      static_directory: static_directory(),
      rel_path: "/",
      public_url: public_url,
    )

  // The handle_request function is partially applied with the context to make
  // the request handler function that only takes a request.
  let handler = router.handle_request(_, ctx)

  // Start the Mist web server.
  let assert Ok(_) =
    wisp_mist.handler(handler, secret_key_base)
    |> mist.new
    |> mist.port(8000)
    |> mist.start

  // The web server runs in new Erlang process, so put this one to sleep while
  // it works concurrently.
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

fn static_directory() -> String {
  // The priv directory is where we store non-Gleam and non-Erlang files,
  // including static assets to be served.
  // This function returns an absolute path and works both in development and in
  // production after compilation.
  let assert Ok(priv_directory) = wisp.priv_directory("app")
  priv_directory <> "/static"
}
