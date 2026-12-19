import app/i18n
import app/pages/home
import app/sql
import birdie
import lustre/element

pub fn homepage_de_test() {
  home.view(i18n.De, fields_helper())
  |> element.to_readable_string
  |> birdie.snap(title: "homepage de")
}

pub fn homepage_en_test() {
  home.view(i18n.En, fields_helper())
  |> element.to_readable_string
  |> birdie.snap(title: "homepage en")
}

fn fields_helper() -> List(sql.ListFieldsRow) {
  [
    sql.ListFieldsRow(
      slug: "testbranche-eins",
      name_de: "Testbranche Eins",
      name_en: "Testing field one",
    ),
    sql.ListFieldsRow(
      slug: "testbranche-zwei",
      name_de: "Testbranche Zwei",
      name_en: "Testing field two",
    ),
  ]
}
