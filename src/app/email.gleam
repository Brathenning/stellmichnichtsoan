import wisp

pub type Email {
  Email(to: String, subject: String, body: String)
}

pub fn log_email(email: Email) -> Result(Nil, Nil) {
  Ok(wisp.log_info(
    "TO: "
    <> email.to
    <> "\nSUBJECT: "
    <> email.subject
    <> "\nBODY: "
    <> email.body,
  ))
}
