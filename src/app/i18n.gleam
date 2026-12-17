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
  InputAriaLabel
  InputPlaceholder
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
    InputAriaLabel -> "Unternehmen suchen"
    InputPlaceholder -> "Unternehmen ABC"
  }
}

fn en(key: Key) -> String {
  case key {
    Tagline -> "Honest, verified reviews of how companies treat applicants"
    SearchButton -> "Search"
    InputAriaLabel -> "Search for companies"
    InputPlaceholder -> "Company XYZ"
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
