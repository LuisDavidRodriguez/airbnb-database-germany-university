-- This view should use as entry point the user_app_id and entity social_account
-- we will have to expand, for each social_account how many others accounts is linked to
-- This will produce many connection records to each social_account.
-- We have to take care of duplicates, because the same app_user_id could have 
-- social_accounts which are linked to the same user through different providers
-- for example:
-- Ana could be linked through Instagram to Fer
-- but Ana could be also linked to Fer through Linkedin. This is the challenge
-- how can we detect these rendundant connections and only get 1 significant connection
-- not mattering whether is through Linkedin or Instagram the important part is that the connection exists.
CREATE VIEW vw_view_social_network_reviews AS 
WITH connections_per_user AS (
	SELECT
		sa_1.app_user_id AS initiating_connection_user_id,
		sa_1.social_account_id,
		sa_1.provider,
		sc.connected_account_id,
		sa_2.app_user_id AS connected_user_id
	FROM social_account sa_1
	JOIN social_connection sc ON sa_1.social_account_id = sc.social_account_id
	JOIN social_account sa_2 ON sa_2.social_account_id = sc.connected_account_id -- we have to get the app_user of the connected_account 
),
distinct_connections_selected AS (  -- removing the duplicates!, here we only get the meaningful connection
	SELECT DISTINCT
		initiating_connection_user_id,
		connected_user_id
	FROM connections_per_user
)
-- Join and return maningful data from the reservation and accommodations
SELECT
	c.initiating_connection_user_id,	
	r.author_user_id,
	r.review_id,
	r.review_type,
	r.stars_count ,
	r."comments",
	CASE
	    WHEN r.review_type = 'Host' THEN a.app_user_id
	    WHEN r.review_type = 'Guest' THEN res.guest_id
	END AS reviewed_user_id,
	
	CASE
	    WHEN r.review_type = 'Accommodation' THEN a.accommodation_id
	END AS reviewed_accommodation_id,
	a."name" AS accommdation_name
FROM distinct_connections_selected c
JOIN review r ON c.connected_user_id = r.author_user_id
JOIN reservation res ON res.reservation_id = r.reservation_id
JOIN accommodation a ON res.accommodation_id = a.accommodation_id;