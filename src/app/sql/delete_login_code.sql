delete from
    login_codes
where
 email_hmac = $1;