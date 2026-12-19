--- migration:up
create function immutable_unaccent(text) returns text
  language sql immutable parallel safe strict
  return public.unaccent('public.unaccent'::regdictionary, $1);

drop index companies_name_trgm;
create index companies_name_search on companies using gin (immutable_unaccent(lower(name)) gin_trgm_ops);

--- migration:down
drop index companies_name_search;
create index companies_name_trgm on companies using gin (name gin_trgm_ops);
drop function immutable_unaccent;

--- migration:end