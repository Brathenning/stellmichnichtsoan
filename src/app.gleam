import gleam/erlang/process
import mist
import wisp
import wisp/wisp_mist

pub fn main() {
  // Here we generate a secret key, but in a real application you would want to
  // load this from somewhere so that it is not regenerated on every restart.
  let secret_key_base = wisp.random_string(64)

  // Start the Mist web server.
  let assert Ok(_) =
    wisp_mist.handler(handle_request, secret_key_base)
    |> mist.new
    |> mist.port(8000)
    |> mist.start

  // The web server runs in new Erlang process, so put this one to sleep while
  // it works concurrently.
  process.sleep_forever()
}

fn handle_request(req: wisp.Request) -> wisp.Response {
  case req {
    _ -> wisp.html_response("Hello", 200)
  }
}
