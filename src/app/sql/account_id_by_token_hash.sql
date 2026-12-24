select 
    account_id 
from 
    sessions 
where 
    token_hash = $1 and expires_at > now();