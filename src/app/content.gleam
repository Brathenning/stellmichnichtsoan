//// Long-form content pages (Impressum, Datenschutz, …), DESIGN.md §6.8.
//// Markdown files in priv/content/{de,en}/<slug>.md, each starting with
//// frontmatter (title, description). Rendered once at startup.

import app/i18n.{type Lang}
import filepath
import gleam/dict.{type Dict}
import gleam/dynamic/decode
import gleam/list
import gleam/result
import lustre/element.{type Element}
import mork
import mork/to_lustre
import simplifile
import yamleam

/// `body` is the rendered Markdown (via mork_to_lustre). `Nil` because
/// server-rendered elements never send messages.
pub type Page {
  Page(title: String, description: String, body: Element(Nil))
}

fn page_decoder(body: Element(Nil)) -> decode.Decoder(Page) {
  use title <- decode.field("title", decode.string)
  use description <- decode.field("description", decode.string)
  decode.success(Page(title:, description:, body:))
}

pub type LoadError {
  CannotRead(path: String, reason: simplifile.FileError)
  UnknownLanguage(path: String)
  CannotParseHeader(path: String, reason: yamleam.YamlError)
  NotMarkdown(path: String)
  LanguageMissing(path: String)
  NoExtension(path: String)
}

/// Reads and renders all content pages below `content_directory`
/// (e.g. "<priv>/content"). Keyed by language and slug (file name without
/// ".md"), e.g. #(De, "impressum").
pub fn load(
  content_directory: String,
) -> Result(Dict(#(Lang, String), Page), LoadError) {
  content_directory
  |> simplifile.get_files
  |> result.map_error(CannotRead(content_directory, _))
  |> result.try(fn(list) { list.try_map(list, load_file) })
  |> result.map(dict.from_list)
}

fn load_file(path: String) -> Result(#(#(Lang, String), Page), LoadError) {
  use split_path <- result.try(path_to_lang_title(path))
  use string <- result.try(
    simplifile.read(path) |> result.map_error(CannotRead(path, _)),
  )
  let #(frontmatter, content) = mork.split_frontmatter_from_input(string)
  let body = mork.parse(content) |> to_lustre.to_lustre |> element.fragment

  use page <- result.try(
    yamleam.parse(frontmatter, page_decoder(body))
    |> result.map_error(CannotParseHeader(path, _)),
  )
  Ok(#(split_path, page))
}

fn path_to_lang_title(path: String) -> Result(#(i18n.Lang, String), LoadError) {
  case
    filepath.base_name(path),
    list.reverse(filepath.split(filepath.directory_name(path)))
  {
    _, [] -> Error(LanguageMissing(path))
    file, [lang_code, ..] -> {
      case
        filepath.extension(file),
        filepath.strip_extension(file),
        i18n.from_lang_code(lang_code)
      {
        Ok("md"), name, Ok(lang) -> Ok(#(lang, name))
        _, _, Error(_) -> Error(UnknownLanguage(path))
        Ok(_), _, _ -> Error(NotMarkdown(path))
        Error(_), _, _ -> Error(NoExtension(path))
      }
    }
  }
}
