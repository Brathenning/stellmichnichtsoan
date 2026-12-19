select 
    fields.slug, 
    fields.name_de, 
    fields.name_en, 
    areas.name_de as area_name_de, 
    areas.name_en as area_name_en, 
    areas.description_de as area_description_de, 
    areas.description_en as area_description_en, 
    areas.slug as area 
from 
    fields 
inner join 
    areas 
on 
    fields.area = areas.slug