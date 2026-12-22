--- migration:up
create table accounts (
  id bigint generated always as identity primary key,
  email_hmac bytea unique not null check (octet_length(email_hmac) = 32),
  created_at timestamptz not null default now()
);

create table login_codes (
  email_hmac bytea primary key check (octet_length(email_hmac) = 32),       -- one active code per address; a new request replaces it
  code_hash bytea not null,
  expires_at timestamptz not null,
  attempts smallint not null default 0 check (attempts >= 0)
);

create table login_requests (         -- rate limiting of code requests (§8.1)
  email_hmac bytea not null check (octet_length(email_hmac) = 32),
  requested_at timestamptz not null default now()
);

create index login_requests_email on login_requests (email_hmac, requested_at);


--- migration:down
drop index login_requests_email;
drop table login_requests;
drop table login_codes;
drop table accounts;
--- migration:end