select 
    name 
from 
    companies 
where 
    slug = $1 and approved;