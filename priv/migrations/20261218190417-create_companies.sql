--- migration:up
create table companies (
  id bigint generated always as identity primary key,
  slug text unique not null check (slug ~ '^[a-z0-9]+(-[a-z0-9]+)*$'),
  name text not null check (name <> ''),
  approved boolean not null default false
);

create table company_domains (           -- the company's own domains only
  domain text primary key check (domain = lower(domain)),
  company_id bigint not null
    references companies(id)
    on delete cascade
);

create extension if not exists pg_trgm;
create extension if not exists unaccent;
create index companies_name_trgm on companies using gin (name gin_trgm_ops);
create index company_domains_company_id on company_domains (company_id);


--- migration:down
drop table company_domains;
drop table companies;
drop extension unaccent;
drop extension pg_trgm;

--- migration:end