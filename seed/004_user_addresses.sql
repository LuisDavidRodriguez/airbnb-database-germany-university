WITH first_20_addresses AS (
	SELECT
		address_id,
		country,
		street,
		ROW_NUMBER() OVER (ORDER BY address_id) AS n -- Since address_id is independent from app_user_id, we want a generic number to join them.
	FROM address
	ORDER BY address_id
	LIMIT 20
),
first_20_users AS (
	SELECT
		app_user_id,
		name,
		last_name,
		ROW_NUMBER() OVER (ORDER BY app_user_id) AS n -- Since address_id is independent from app_user_id, we want a generic number to join them.
	FROM app_user
	ORDER BY app_user_id
	LIMIT 20
),
mocked_user_address AS (
	SELECT
		'Alias-' || n AS alias, -- the generated number from previous CTE to append and generate Alias-{number}
		'Note-' || n AS notes,  -- the generated number from previous CTE to append and generate Note-{number}
		n
	FROM first_20_users
),
user_addresses_to_be_inserted AS (    --We have to join the 3 CTEs, this data would be inserted into user_address
	SELECT
	    u.app_user_id,
	    u.name,
	    a.address_id,
	    a.country,
	    a.street,
	    m.alias,
	    m.notes
	  FROM first_20_users u
	  JOIN first_20_addresses a ON  a.n = u.n
	  JOIN mocked_user_address m ON m.n = u.n
	  ORDER BY u.app_user_id
  )

-- Insert only the requiered attributes from the join of 3 CTEs
INSERT INTO user_address (address_id, app_user_id, alias, address_notes)
SELECT address_id, app_user_id, alias, notes
FROM user_addresses_to_be_inserted;

-- This query validates our Joined Table inheritence pattern.
-- Commented to not flood the PowerShell when running this seeding
-- SELECT
-- 	u.name,
-- 	a.country,
-- 	a.number_ext,
-- 	a.street,
-- 	user_address.alias,
-- 	user_address.address_notes,
-- 	user_address.address_id,
-- 	user_address.app_user_id
-- FROM user_address
-- JOIN app_user u ON u.app_user_id = user_address.app_user_id
-- JOIN address a ON a.address_id  = user_address.address_id;
