insert into login_codes (email_hmac,code_hash,expires_at,attempts) values
($1, $2, now() + interval '10 minutes', 0)
on conflict (email_hmac) do update set expires_at = now() + interval '10 minutes',attempts = 0,code_hash=excluded.code_hash;