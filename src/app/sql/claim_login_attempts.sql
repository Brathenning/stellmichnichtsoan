update login_codes set attempts = attempts + 1
where email_hmac = $1 and expires_at > now() and attempts < 5
returning code_hash;