--- migration:up
create table areas (
  slug text primary key check (slug ~ '^[a-z0-9]+(-[a-z0-9]+)*$'),
  name_de text not null check (name_de <> ''),             -- short, for navigation
  name_en text not null check (name_en <> ''),
  description_de text,               -- longer: subfields, synonyms (page + search)
  description_en text
);

create table fields (
  slug text primary key check (slug ~ '^[a-z0-9]+(-[a-z0-9]+)*$'),             -- /at/branchen/{slug}
  area text not null references areas(slug),
  name_de text not null check (name_de <> ''),
  name_en text not null check (name_en <> ''),
  description_de text,
  description_en text
);

create table roles (
  id int generated always as identity primary key,
  field text not null references fields(slug),
  slug text not null unique check (slug ~ '^[a-z0-9]+(-[a-z0-9]+)*$'),         -- /at/berufe/{slug}, unique across fields
  name_de text not null check (name_de <> ''),
  name_en text not null check (name_en <> ''),
  description_de text,
  description_en text
);

insert into areas (slug, name_de, name_en, description_de, description_en) values
    ('bau', 'Bau', 'Construction', 'Bau, Baunebengewerbe, Holz & Gebäudetechnik', 'Construction, Ancillary Construction Trades, Timber and Building Services'),
    ('material', 'Material', 'Materials', 'Bergbau, Rohstoffe, Glas, Keramik & Stein', 'Mining, Raw Materials, Glass, Ceramics and Stone'),
    ('kaufmaennisch', 'Wirtschaft & Recht', 'Economy and Law', 'Büro, Marketing, Finanz, Recht & Sicherheit', 'Office, Marketing, Finance, Legal and Security'),
    ('chemie', 'Chemie & Lebensmittel', 'Chemicals and Food', 'Chemie, Biotechnologie, Lebensmittel & Kunststoffe', 'Chemicals, Biotechnology, Food and Plastics'),
    ('technik', 'Elektrotechnik & IT', 'Electrical Engineering and IT', 'Elektrotechnik, Elektronik, Telekommunikation & IT', 'Electrical Engineering, Electronics, Telecommunications and IT'),
    ('gueter-verkehr', 'Handel & Logistik', 'Retail and Logistics', 'Handel, Logistik & Verkehr', 'Retail, Logistics and Transport'),
    ('agrar', 'Land- & Forstwirtschaft', 'Agriculture and Forestry', 'Landwirtschaft, Gartenbau & Forstwirtschaft', 'Agriculture, Horticulture and Forestry'),
    ('maschinen-metall', 'Maschinen & Metall', 'Machinery and Metal', 'Maschinenbau, Kfz & Metall', 'Mechanical Engineering, Automotive and Metalworking'),
    ('medien-kunst', 'Medien & Kunst', 'Media and Arts', 'Medien, Grafik, Design, Druck, Kunst & Kunsthandwerk', 'Media, Graphics, Design, Printing, Art and Crafts'),
    ('facility-anlern', 'Reinigung & Hilfsberufe', 'Cleaning and Support Work', 'Reinigung, Hausbetreuung, Anlern- & Hilfsberufe', 'Cleaning, Property Maintenance, Semi-Skilled and Unskilled Occupations'),
    ('gesundheit-soziales', 'Gesundheit & Soziales', 'Health and Social Care', 'Soziales, Gesundheit & Schönheitspflege', 'Social Care, Health and Beauty'),
    ('textil', 'Textil & Mode', 'Textiles and Fashion', 'Textil und Bekleidung, Mode & Leder', 'Textiles and Clothing, Fashion and Leather'),
    ('tourismus-freizeit', 'Tourismus & Gastronomie', 'Tourism and Hospitality', 'Tourismus, Gastgewerbe & Freizeit', 'Tourism, Hospitality and Leisure'),
    ('umwelt', 'Umwelt', 'Environment', null, null),
    ('wissenschaft-bildung', 'Wissenschaft & Bildung', 'Science and Education', 'Wissenschaft, Bildung, Forschung & Entwicklung', 'Science, Education, Research and Development');

-- Fields: at least one per area, so no area is empty on the home page.
insert into fields (slug, area, name_de, name_en) values
    ('hoch-tiefbau', 'bau', 'Hoch- & Tiefbau', 'Building and Civil Engineering'),
    ('ausbau', 'bau', 'Ausbau & Baunebengewerbe', 'Finishing Trades'),
    ('holz', 'bau', 'Holz & Tischlerei', 'Wood and Carpentry'),
    ('gebaeudetechnik', 'bau', 'Gebäudetechnik', 'Building Services'),
    ('bergbau-rohstoffe', 'material', 'Bergbau & Rohstoffe', 'Mining and Raw Materials'),
    ('glas-keramik-stein', 'material', 'Glas, Keramik & Stein', 'Glass, Ceramics and Stone'),
    ('buero-verwaltung', 'kaufmaennisch', 'Büro & Verwaltung', 'Office and Administration'),
    ('finanzen', 'kaufmaennisch', 'Finanzen & Rechnungswesen', 'Finance and Accounting'),
    ('marketing-kommunikation', 'kaufmaennisch', 'Marketing & Kommunikation', 'Marketing and Communication'),
    ('recht', 'kaufmaennisch', 'Recht', 'Law'),
    ('sicherheit', 'kaufmaennisch', 'Sicherheit', 'Security'),
    ('chemie-pharma', 'chemie', 'Chemie & Pharma', 'Chemicals and Pharmaceuticals'),
    ('biotechnologie', 'chemie', 'Biotechnologie', 'Biotechnology'),
    ('lebensmittel', 'chemie', 'Lebensmittel', 'Food Production'),
    ('kunststoffe', 'chemie', 'Kunststoffe', 'Plastics'),
    ('it-software', 'technik', 'IT & Softwareentwicklung', 'IT and Software Development'),
    ('elektrotechnik', 'technik', 'Elektrotechnik & Elektronik', 'Electrical Engineering and Electronics'),
    ('telekommunikation', 'technik', 'Telekommunikation', 'Telecommunications'),
    ('handel', 'gueter-verkehr', 'Handel & Verkauf', 'Retail and Sales'),
    ('logistik', 'gueter-verkehr', 'Logistik & Lager', 'Logistics and Warehousing'),
    ('verkehr', 'gueter-verkehr', 'Verkehr & Transport', 'Traffic and Transport'),
    ('landwirtschaft', 'agrar', 'Landwirtschaft', 'Agriculture'),
    ('gartenbau', 'agrar', 'Gartenbau', 'Horticulture'),
    ('forstwirtschaft', 'agrar', 'Forstwirtschaft', 'Forestry'),
    ('maschinenbau', 'maschinen-metall', 'Maschinenbau', 'Mechanical Engineering'),
    ('kfz', 'maschinen-metall', 'Kfz-Technik', 'Automotive'),
    ('metall', 'maschinen-metall', 'Metallbearbeitung', 'Metalworking'),
    ('medien', 'medien-kunst', 'Medien & Journalismus', 'Media and Journalism'),
    ('grafik-design', 'medien-kunst', 'Grafik & Design', 'Graphics and Design'),
    ('druck', 'medien-kunst', 'Druck', 'Printing'),
    ('kunst-kunsthandwerk', 'medien-kunst', 'Kunst & Kunsthandwerk', 'Art and Crafts'),
    ('reinigung', 'facility-anlern', 'Reinigung', 'Cleaning'),
    ('hausbetreuung', 'facility-anlern', 'Hausbetreuung', 'Property Maintenance'),
    ('hilfsberufe', 'facility-anlern', 'Anlern- & Hilfsberufe', 'Semi-Skilled and Unskilled Work'),
    ('gesundheit-pflege', 'gesundheit-soziales', 'Gesundheit & Pflege', 'Health and Nursing'),
    ('soziales', 'gesundheit-soziales', 'Soziales', 'Social Work'),
    ('schoenheitspflege', 'gesundheit-soziales', 'Schönheitspflege', 'Beauty Care'),
    ('textil-bekleidung', 'textil', 'Textil & Bekleidung', 'Textiles and Clothing'),
    ('mode-leder', 'textil', 'Mode & Leder', 'Fashion and Leather'),
    ('gastronomie', 'tourismus-freizeit', 'Gastronomie', 'Food Service'),
    ('hotellerie', 'tourismus-freizeit', 'Hotellerie', 'Hotels'),
    ('reisen-freizeit', 'tourismus-freizeit', 'Reisen & Freizeit', 'Travel and Leisure'),
    ('umweltschutz', 'umwelt', 'Umweltschutz & Umwelttechnik', 'Environmental Protection and Technology'),
    ('forschung-entwicklung', 'wissenschaft-bildung', 'Forschung & Entwicklung', 'Research and Development'),
    ('bildung', 'wissenschaft-bildung', 'Bildung & Unterricht', 'Education and Teaching');


--- migration:down
drop table roles;
drop table fields;
drop table areas;

--- migration:end