//// UI languages and translations (DESIGN.md §6.9).
//// Pure module: only gleam_stdlib imports allowed (DESIGN.md §5.1).

import gleam/int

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
  FieldHeader
  HomeDescription
  Impressum
  PrivacyPolicy
  CompanyDescription(name: String)
  SearchTitle
  SearchResultTitle(query: String)
  SearchDesc
  SearchResultDesc(query: String)
  SearchResultHeader(count: Int, query: String)
  NoCompaniesFound
  SearchWarningEmptyQuery
  SearchWarningTooLong
  LoginEmailSubject
  LoginEmailBody(code: String)
  LoginHeader
  LoginTitle
  LoginDescription
  EmailButton
  EmailWarning
  EmailInputLabel
  LoginCodeExpired
  CodeButton
  CodeHeader
  CodeWarning
}

/// Returns translated `Key` as `String`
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
    CompanyInputPlaceholder -> "Unternehmen suchen"
    HomeDescription ->
      "Anonyme, verifizierte Bewertungen von Bewerbungsprozessen: Wie lange warten Bewerber:innen, wie fair ist der Ablauf?"
    Impressum -> "Impressum"
    PrivacyPolicy -> "Datenschutz"
    CompanyDescription(name:) ->
      "Wie gut behandelt " <> name <> " Bewerber:innen?"
    FieldHeader -> "Berufsfelder"
    SearchTitle -> "Unternehmen suchen"
    SearchResultTitle(query:) -> "Suche: " <> query
    SearchDesc ->
      "Suche nach Firmen, um herauszufinden, wie gut sie Bewerber:innen behandeln."
    SearchResultDesc(query:) ->
      "Finde heraus, wie gut Firmen \""
      <> query
      <> "\" Bewerber:innen behandeln."
    // "Treffer" is the same in singular and plural.
    SearchResultHeader(count:, query:) ->
      int.to_string(count) <> " Treffer für „" <> query <> "“"
    NoCompaniesFound -> "Keine passenden Unternehmen gefunden."
    SearchWarningEmptyQuery -> "Bitte gib einen Suchbegriff ein."
    SearchWarningTooLong -> "Der Suchbegriff ist zu lang. Bitte kürze ihn."
    LoginEmailSubject -> "Dein Anmeldecode für Stell mich nicht so an!"
    LoginEmailBody(code:) ->
      "Hallo,\n\n"
      <> "dein Anmeldecode lautet: "
      <> code
      <> "\n\nDer Code ist 10 Minuten gültig. "
      <> "Falls du keinen Code angefordert hast, kannst du diese E-Mail ignorieren."
      <> "\n\nViele Grüße\nStell mich nicht so an!"
    LoginHeader -> "Anmelden"
    LoginTitle -> "Anmelden"
    LoginDescription ->
      "Melde dich mit deiner E-Mail-Adresse an, um Bewerbungsprozesse zu bewerten."
    EmailButton -> "Code senden"
    EmailWarning -> "Bitte gib eine gültige E-Mail-Adresse ein."
    EmailInputLabel -> "E-Mail-Adresse"
    LoginCodeExpired ->
      "Code abgelaufen oder in einem anderen Browser eingegeben."
    CodeButton -> "Verifizieren"
    CodeHeader -> "Gib den Einmal-Code ein."
    CodeWarning -> "Der Code muss aus sechs Ziffern bestehen."
  }
}

fn en(key: Key) -> String {
  case key {
    Tagline -> "Honest, verified reviews of how companies treat applicants"
    SearchButton -> "Search"
    CompanyInputAriaLabel -> "Search for companies"
    CompanyInputPlaceholder -> "Search for companies"
    HomeDescription ->
      "Honest, verified reviews of how companies treat applicants: How long do applicants have to wait, how fair is the process?"
    Impressum -> "Legal notice (Impressum)"
    PrivacyPolicy -> "Privacy policy"
    CompanyDescription(name:) ->
      "How well does " <> name <> " treat applicants?"
    FieldHeader -> "Career fields"
    SearchTitle -> "Search companies"
    SearchResultTitle(query:) -> "Search: " <> query
    SearchDesc ->
      "Search for companies, to find out how well they treat applicants."
    SearchResultDesc(query:) ->
      "Find out how well companies \"" <> query <> "\" treat applicants."
    SearchResultHeader(count: 1, query:) -> "1 result for “" <> query <> "”"
    SearchResultHeader(count:, query:) ->
      int.to_string(count) <> " results for “" <> query <> "”"
    NoCompaniesFound -> "No matching companies found."
    SearchWarningEmptyQuery -> "Please enter a search term."
    SearchWarningTooLong -> "The search term is too long. Please shorten it."
    LoginEmailSubject -> "Your login code for Stell mich nicht so an!"
    LoginEmailBody(code:) ->
      "Hello,\n\n"
      <> "your login code is: "
      <> code
      <> "\n\nThe code is valid for 10 minutes. "
      <> "If you didn't request a code, you can ignore this email."
      <> "\n\nBest regards\nStell mich nicht so an!"
    LoginHeader -> "Log in"
    LoginTitle -> "Log in"
    LoginDescription ->
      "Log in with your email address to review application processes."
    EmailButton -> "Send code"
    EmailWarning -> "Please enter a valid email address."
    EmailInputLabel -> "Email address"
    LoginCodeExpired ->
      "Code expired or has been entered in a different browser."
    CodeButton -> "Verify"
    CodeHeader -> "Enter One Time Code"
    CodeWarning -> "Code must be six Digits."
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
