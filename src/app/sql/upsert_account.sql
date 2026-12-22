insert into accounts (email_hmac) values
($1) on conflict (email_hmac) do update set email_hmac = excluded.email_hmac
returning id;