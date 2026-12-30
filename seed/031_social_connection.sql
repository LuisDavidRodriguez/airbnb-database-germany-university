-- For this seeding I'm going to get the data from social_accounts
-- separate them by provider and use a n column to join the numbers
-- and do not worry about the id.
-- Afterwards I need to join them and insert the accounts_id to the social_connection
WITH instagram_provider AS (
	SELECT
	*,
	ROW_NUMBER() OVER (ORDER BY social_account_id) AS n
	FROM social_account
	WHERE provider = 'Instagram'
),
linkedin_provider AS (
	SELECT
	*,
	ROW_NUMBER() OVER (ORDER BY social_account_id) AS n
	FROM social_account
	WHERE provider = 'LinkedIn'
),
facebook_provider AS (
	SELECT
	*,
	ROW_NUMBER() OVER (ORDER BY social_account_id) AS n
	FROM social_account
	WHERE provider = 'Facebook'
),
-- This will connect instagram accounts using n row.
-- I'll deliverately leave the first n 2 items without connections
synthetic_instagram_connections (n_initiating, n_connected) AS (
    VALUES
        (3, 4), (3, 8),

        (4, 3), (4, 5), (4, 6),

        (5, 4), (5, 7), (5, 10),

        (6, 4), (6, 8), (6, 9),

        (7, 5), (7, 11), (8, 9),
        
        (8, 12),
        
        (9, 8), (9, 3),

        (10, 5), (10, 11), (10, 12),

        (11, 10), (11, 7),

        (12, 8), (12, 10)
),
-- For LinkedIn, let's simulate mutual professional connections,
-- I'll deliverately leave the first n 2 items without connections
synthetic_linkedin_connections (n_initiating, n_connected) AS (
    VALUES
        (3, 4),  (4, 3),
        (3, 6),  (6, 3),
        (3, 9),  (9, 3),

        (4, 5),  (5, 4),
        (4, 7),  (7, 4),

        (5, 8),  (8, 5),

        (6, 8),  (8, 6),
        (6, 10), (10, 6),

        (7, 9),  (9, 7),

        (8, 11), (11, 8),

        (9, 10), (10, 9),

        (10, 12), (12, 10)
),
-- For Facebook, let's simulate mutual connections,
-- I'll deliverately leave the first n 2 items without connections
synthetic_facebook_connections (n_initiating, n_connected) AS (
    VALUES
        (3, 4),  (4, 3),
        (3, 6),  (6, 3),
        (3, 9),  (9, 3),

        (4, 5),  (5, 4),
        (4, 8),  (8, 4),

        (5, 6),  (6, 5),
        (5, 10), (10, 5),

        (6, 7),  (7, 6),
        (6, 8),  (8, 6),

        (7, 9),  (9, 7),
        (7, 12), (12, 7),

        (8, 10), (10, 8),

        (9, 11), (11, 9),

        (10, 12), (12, 10),

        (11, 12), (12, 11)
),
-- We have to resolve the n column with the account_id
resolved_instagram_n_connection_to_social_account_id AS (
	SELECT
		sa.social_account_id AS initiating_social_account_id,
		sb.social_account_id AS connected_social_account_id
	FROM synthetic_instagram_connections sc
	JOIN instagram_provider sa ON sc.n_initiating = sa.n
	JOIN instagram_provider sb ON sc.n_connected = sb.n
),
-- We have to resolve the n column with the account_id
resolved_linkedin_n_connection_to_social_account_id AS (
	SELECT
		sa.social_account_id AS initiating_social_account_id,
		sb.social_account_id AS connected_social_account_id
	FROM synthetic_linkedin_connections sc
	JOIN linkedin_provider sa ON sc.n_initiating = sa.n
	JOIN linkedin_provider sb ON sc.n_connected = sb.n
),
-- We have to resolve the n column with the account_id
resolved_facebook_n_connection_to_social_account_id AS (
	SELECT
		sa.social_account_id AS initiating_social_account_id,
		sb.social_account_id AS connected_social_account_id
	FROM synthetic_facebook_connections sc
	JOIN facebook_provider sa ON sc.n_initiating = sa.n
	JOIN facebook_provider sb ON sc.n_connected = sb.n
)
INSERT INTO social_connection (social_account_id, connected_account_id)
SELECT * FROM
resolved_instagram_n_connection_to_social_account_id
UNION ALL
SELECT * FROM
resolved_linkedin_n_connection_to_social_account_id
UNION ALL
SELECT * FROM
resolved_facebook_n_connection_to_social_account_id;
--RETURNING *;
-- Commented to not flood the PowerShell console