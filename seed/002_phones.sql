-- This SQL generates phone numbers using a dinamic "n" value calculated from app_user data
INSERT INTO phone(
  app_user_id,
  phone_number,
  is_verified,
  is_primary
)
SELECT
  app_user_id,
  '+525500' || LPAD(n::TEXT, 6, '0'),  --we use a generated number "n" and padded it with leading 0. It generates always a number of 6 chars.
  TRUE,
  TRUE
FROM (
    SELECT
      app_user_id,
      ROW_NUMBER() OVER (ORDER BY email) AS n -- Generate a deterministic number, this will help us to create a phone number dinamically.
      FROM app_user
      WHERE email LIKE 'test.user%@example.com'
) AS users;

-- To test after insertion!
select 
	u.email,
	p.phone_number,
	p.is_verified,
	p.is_primary
from phone p
join app_user u on p.app_user_id  = u.app_user_id
order by u.email;