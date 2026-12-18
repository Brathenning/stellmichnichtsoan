import app/i18n
import app/pages/company
import birdie
import lustre/element

pub fn unternehmen_de_test() {
  company.view(i18n.De, "Testunternehmen")
  |> element.to_readable_string
  |> birdie.snap(title: "unternehmen de")
}
