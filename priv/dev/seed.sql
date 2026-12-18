-- Example data for local development only. Run with `just seed`.
-- Wipes the tables first, so it can be run as often as you like.

truncate companies restart identity cascade;

insert into companies (slug, name, approved) values
  ('beispiel-software-gmbh', 'Beispiel Software GmbH', true),
  ('oesterreichische-musterbank-ag', 'Österreichische Musterbank AG', true),
  ('kaffeehaus-kultur-kg', 'Kaffeehaus Kultur KG', true),
  ('noch-nicht-geprueft-gmbh', 'Noch nicht geprüft GmbH', false);

insert into company_domains (domain, company_id)
select d.domain, c.id
from (values
  ('beispiel-software.at', 'beispiel-software-gmbh'),
  ('beispiel.dev', 'beispiel-software-gmbh'),
  ('musterbank.at', 'oesterreichische-musterbank-ag'),
  ('kaffeehaus-kultur.at', 'kaffeehaus-kultur-kg'),
  ('ungeprueft.at', 'noch-nicht-geprueft-gmbh')
) as d(domain, slug)
join companies c on c.slug = d.slug;
