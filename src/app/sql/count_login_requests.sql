select
  count(*) filter (where requested_at > now() - interval '15 minutes') as requests_in_15_minutes,
  count(*) as requests_in_day
from login_requests
where email_hmac = $1
  and requested_at > now() - interval '1 day'