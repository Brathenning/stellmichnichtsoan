import app/i18n
import app/pages/login
import birdie
import lustre/element

pub fn login_fresh_de_test() {
  login.view(login.Fresh, i18n.De)
  |> element.to_readable_string
  |> birdie.snap(title: "login form fresh de")
}

pub fn login_invalid_de_test() {
  login.view(login.InvalidEmail("invalid_mail.test"), i18n.De)
  |> element.to_readable_string
  |> birdie.snap(title: "login form invalid de")
}
