--- migration:up
create table sessions (
  token_hash bytea primary key check (octet_length(token_hash) = 32),
  account_id bigint not null references accounts(id) on delete cascade,
  expires_at timestamptz not null default now() + interval '30 days'
);

create index sessions_account_id on sessions(account_id);
--- migration:down
drop table sessions;

--- migration:end