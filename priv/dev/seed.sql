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
  ('technik', 'backend', 'Backend-Entwicklung', 'Backend Development'),
  ('technik', 'frontend', 'Frontend-Entwicklung', 'Frontend Development'),
  ('technik', 'data', 'Data Science & Analytics', 'Data Science and Analytics'),
  ('technik', 'devops', 'DevOps & Systemadministration', 'DevOps and System Administration'),
  ('kaufmaennisch', 'buchhaltung', 'Buchhaltung & Controlling', 'Accounting and Controlling'),
  ('kaufmaennisch', 'marketing', 'Marketing & Kommunikation', 'Marketing and Communication'),
  ('kaufmaennisch', 'personal', 'Personalwesen', 'Human Resources'),
  ('gesundheit-soziales', 'pflege', 'Pflege', 'Nursing'),
  ('gesundheit-soziales', 'sozialarbeit', 'Sozialarbeit', 'Social Work'),
  ('tourismus-freizeit', 'service', 'Service & Gastronomie', 'Service and Hospitality'),
  ('tourismus-freizeit', 'kueche', 'Küche', 'Kitchen'),
  ('wissenschaft-bildung', 'forschung', 'Forschung', 'Research'),
  ('wissenschaft-bildung', 'lehre', 'Lehre & Unterricht', 'Teaching');
