--- migration:up

create table fields (
  slug text primary key check (slug ~ '^[a-z0-9]+(-[a-z0-9]+)*$'),
  name_de text not null check (name_de <> ''),
  name_en text not null check (name_en <> '')
);

insert into fields (slug, name_de, name_en) values
    ('bau', 'Bau, Baunebengewerbe, Holz & Gebäudetechnik', 'Construction, Ancillary Construction Trades, Timber and Building Services'),
    ('material', 'Bergbau, Rohstoffe, Glas, Keramik & Stein', 'Mining, Raw Materials, Glass, Ceramics and Stone'),
    ('kaufmaennisch', 'Büro, Marketing, Finanz, Recht & Sicherheit', 'Office, Marketing, Finance, Legal and Security'),
    ('chemie', 'Chemie, Biotechnologie, Lebensmittel & Kunststoffe', 'Chemicals, Biotechnology, Food and Plastics'),
    ('technik', 'Elektrotechnik, Elektronik, Telekommunikation & IT', 'Electrical Engineering, Electronics, Telecommunications and IT'),
    ('gueter-verkehr','Handel, Logistik & Verkehr','Retail, Logistics and Transport'),
    ('agrar','Landwirtschaft, Gartenbau & Forstwirtschaft','Agriculture, Horticulture and Forestry'),
    ('maschinen-metall','Maschinenbau, Kfz & Metall','Mechanical Engineering, Automotive and Metalworking'),
    ('medien-kunst','Medien, Grafik, Design, Druck, Kunst & Kunsthandwerk','Media, Graphics, Design, Printing, Art and Crafts'),
    ('facility-anlern','Reinigung, Hausbetreuung, Anlern- & Hilfsberufe','Cleaning, Property Maintenance, Semi-Skilled and Unskilled Occupations'),
    ('gesundheit-soziales','Soziales, Gesundheit & Schönheitspflege','Social Care, Health and Beauty'),
    ('textil','Textil und Bekleidung, Mode & Leder','Textiles and Clothing, Fashion and Leather'),
    ('tourismus-freizeit','Tourismus, Gastgewerbe & Freizeit','Tourism, Hospitality and Leisure'),
    ('umwelt','Umwelt','Environment'),
    ('wissenschaft-bildung','Wissenschaft, Bildung & Forschung und Entwicklung','Science, Education and Research and Development');


create table roles (
  id int generated always as identity primary key,
  field text not null references fields(slug),
  slug text not null check (slug ~ '^[a-z0-9]+(-[a-z0-9]+)*$'),
  name_de text not null check (name_de <> ''),
  name_en text not null check (name_en <> ''),
  unique (field, slug)
);
--- migration:down
drop table roles;
drop table fields;

--- migration:end