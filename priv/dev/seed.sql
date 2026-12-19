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

-- Roles: example entries for a few fields. Fields themselves come from the
-- migration (reference data), so they are not touched here.
truncate roles restart identity;

insert into roles (field, slug, name_de, name_en) values
  ('it-software', 'backend', 'Backend-Entwicklung', 'Backend Development'),
  ('it-software', 'frontend', 'Frontend-Entwicklung', 'Frontend Development'),
  ('it-software', 'data', 'Data Science & Analytics', 'Data Science and Analytics'),
  ('it-software', 'devops', 'DevOps & Systemadministration', 'DevOps and System Administration'),
  ('finanzen', 'buchhaltung', 'Buchhaltung & Controlling', 'Accounting and Controlling'),
  ('marketing-kommunikation', 'marketing', 'Marketing & Kommunikation', 'Marketing and Communication'),
  ('buero-verwaltung', 'personal', 'Personalwesen', 'Human Resources'),
  ('verkehr', 'lkw-fahrer', 'LKW-Fahrer:in', 'Truck Driver'),
  ('gesundheit-pflege', 'pflege', 'Pflege', 'Nursing'),
  ('soziales', 'sozialarbeit', 'Sozialarbeit', 'Social Work'),
  ('gastronomie', 'service', 'Service', 'Service'),
  ('gastronomie', 'kueche', 'Küche', 'Kitchen'),
  ('forschung-entwicklung', 'forschung', 'Forschung', 'Research'),
  ('bildung', 'lehre', 'Lehre & Unterricht', 'Teaching');
