//// UI languages and translations (DESIGN.md §6.9).
//// Pure module: only gleam_stdlib imports allowed (DESIGN.md §5.1).

/// German is the default (no URL prefix); English lives under /en/.
pub type Lang {
  De
  En
}

pub type Key {
  Tagline
  SearchButton
  CompanyInputAriaLabel
  CompanyInputPlaceholder
  FieldNavAriaLabel
  HomeDescription
  Impressum
  PrivacyPolicy
  CompanyDescription(name: String)
}

pub fn t(lang: Lang, key: Key) -> String {
  case lang {
    De -> de(key)
    En -> en(key)
  }
}

fn de(key: Key) -> String {
  case key {
    Tagline -> "Verifizierte Bewertungen von Bewerbungsprozessen"
    SearchButton -> "Suchen"
    CompanyInputAriaLabel -> "Unternehmen suchen"
    CompanyInputPlaceholder -> "Unternehmen ABC"
    HomeDescription ->
      "Anonyme, verifizierte Bewertungen von Bewerbungsprozessen: Wie lange warten Bewerber:innen, wie fair ist der Ablauf?"
    Impressum -> "Impressum"
    PrivacyPolicy -> "Datenschutz"
    CompanyDescription(name:) ->
      "Wie gut behandelt " <> name <> " Bewerber:innen?"
    FieldNavAriaLabel -> "Berufsfelder"
  }
}

fn en(key: Key) -> String {
  case key {
    Tagline -> "Honest, verified reviews of how companies treat applicants"
    SearchButton -> "Search"
    CompanyInputAriaLabel -> "Search for companies"
    CompanyInputPlaceholder -> "Company XYZ"
    HomeDescription ->
      "Honest, verified reviews of how companies treat applicants: How long do applicants have to wait, how fair is the process?"
    Impressum -> "Legal notice (Impressum)"
    PrivacyPolicy -> "Privacy policy"
    CompanyDescription(name:) ->
      "How well does " <> name <> " treat applicants?"
    FieldNavAriaLabel -> "Career fields"
  }
}

/// takes a path /to/somewhere and returns /en/to/somewhere
pub fn path(lang: Lang, path: String) -> String {
  case lang {
    De -> path
    En -> "/en" <> path
  }
}

pub fn lang_code(lang: Lang) -> String {
  case lang {
    De -> "de"
    En -> "en"
  }
}

pub fn from_lang_code(lang_code: String) -> Result(Lang, Nil) {
  case lang_code {
    "de" -> Ok(De)
    "en" -> Ok(En)
    _ -> Error(Nil)
  }
}

pub fn other_lang(lang: Lang) -> Lang {
  case lang {
    De -> En
    En -> De
  }
}

pub fn other_lang_name(lang: Lang) -> String {
  case lang {
    De -> "English"
    En -> "Deutsch"
  }
}
