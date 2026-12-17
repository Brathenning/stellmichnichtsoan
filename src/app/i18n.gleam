//// UI languages and translations (DESIGN.md §6.9).
//// Pure module: only gleam_stdlib imports allowed (DESIGN.md §5.1).

/// German is the default (no URL prefix); English lives under /en/.
pub type Lang {
  De
  En
}

pub fn homepage_title(lang: Lang) -> String {
  tagline(lang)
}

pub fn tagline(lang: Lang) -> String {
  case lang {
    De -> "Verifizierte Bewertungen von Bewerbungsprozessen"
    En -> "Honest, verified reviews of how companies treat applicants"
  }
}

pub fn search_button(lang: Lang) -> String {
  case lang {
    De -> "Suchen"
    En -> "Search"
  }
}

pub fn input_aria_label(lang: Lang) -> String {
  case lang {
    De -> "Unternehmen suchen"
    En -> "Search for companies"
  }
}

pub fn input_placeholder(lang: Lang) -> String {
  case lang {
    De -> "Unternehmen ABC"
    En -> "Company XYZ"
  }
}

/// takes a path /to/somewhere and returns /en/to/somewhere
pub fn path(lang: Lang, path: String) -> String {
  case lang {
    De -> path
    En -> "/en" <> path
  }
}
