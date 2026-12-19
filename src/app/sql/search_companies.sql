select 
    slug,
    name
from
    companies
where approved
  and ( immutable_unaccent(lower($1)) <% immutable_unaccent(lower(name))          -- typo-tolerant, matches part of the name
     or immutable_unaccent(lower(name)) like '%' || immutable_unaccent(lower($1)) || '%' )   -- exact substring
order by word_similarity(immutable_unaccent(lower($1)), immutable_unaccent(lower(name))) desc
limit 20