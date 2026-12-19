import app/i18n
import app/pages/home
import app/sql
import birdie
import gleam/option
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
      name_de: "Testbranche 1, Bereich 1",
      name_en: "Testing field 1, area 1",
      area_name_de: "Bereich 1",
      area_name_en: "Area 1",
      area_description_de: option.Some("Bereich 1 Beschreibung"),
      area_description_en: option.Some("Area 1 Description"),
      area: "bereich-eins",
    ),
    sql.ListFieldsRow(
      slug: "testbranche-zwei",
      name_de: "Testbranche 2, Bereich 1",
      name_en: "Testing field 2, area 1",
      area_name_de: "Bereich 1",
      area_name_en: "Area 1",
      area_description_de: option.Some("Bereich 1 Beschreibung"),
      area_description_en: option.Some("Area 1 Description"),
      area: "bereich-eins",
    ),
    sql.ListFieldsRow(
      slug: "testbranche-drei",
      name_de: "Testbranche 3, Bereich 2",
      name_en: "Testing field 3, area 2",
      area_name_de: "Bereich 2",
      area_name_en: "Area 2",
      area_description_de: option.Some("Bereich 2 Beschreibung"),
      area_description_en: option.Some("Area 2 Description"),
      area: "bereich-zwei",
    ),
    sql.ListFieldsRow(
      slug: "testbranche-vier",
      name_de: "Testbranche 4, Bereich 3",
      name_en: "Testing field 4, area 3",
      area_name_de: "Bereich 3",
      area_name_en: "Area 3",
      area_description_de: option.Some("Bereich 3 Beschreibung"),
      area_description_en: option.Some("Area 3 Description"),
      area: "bereich-drei",
    ),
    sql.ListFieldsRow(
      slug: "testbranche-fünf",
      name_de: "Testbranche 5, Bereich 3",
      name_en: "Testing field 5, area 3",
      area_name_de: "Bereich 3",
      area_name_en: "Area 3",
      area_description_de: option.Some("Bereich 3 Beschreibung"),
      area_description_en: option.Some("Area 3 Description"),
      area: "bereich-drei",
    ),
    sql.ListFieldsRow(
      slug: "testbranche-sechs",
      name_de: "Testbranche 6, Bereich 3",
      name_en: "Testing field 6, area 3",
      area_name_de: "Bereich 3",
      area_name_en: "Area 3",
      area_description_de: option.Some("Bereich 3 Beschreibung"),
      area_description_en: option.Some("Area 3 Description"),
      area: "bereich-drei",
    ),
    sql.ListFieldsRow(
      slug: "testbranche-sieben",
      name_de: "Testbranche 7, Bereich 3",
      name_en: "Testing field 7, area 3",
      area_name_de: "Bereich 3",
      area_name_en: "Area 3",
      area_description_de: option.Some("Bereich 3 Beschreibung"),
      area_description_en: option.Some("Area 3 Description"),
      area: "bereich-drei",
    ),
  ]
}
