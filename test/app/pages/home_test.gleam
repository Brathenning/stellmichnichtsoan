import app/i18n
import app/pages/home
import birdie
import lustre/element

pub fn homepage_de_test() {
  home.view(i18n.De)
  |> element.to_readable_string
  |> birdie.snap(title: "homepage de")
}

pub fn homepage_en_test() {
  home.view(i18n.En)
  |> element.to_readable_string
  |> birdie.snap(title: "homepage en")
}
