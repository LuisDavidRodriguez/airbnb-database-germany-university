-- For this seeding,
-- we need 2 FK an accommodation_id and a guest_id
-- I think I'll get the accommodation availables not drafts or inactives, then using n we will join them using synthetic data, this data should be in the future
-- I'd like also to add some reservations to the properties which are inactive
-- For drfts I'm not going to add reservations.
-- How to assign them to the users?
-- we would need to get the app_users limit them to 20 and again use ROW_NUMBER()
-- I know I Know I have relied to much in ROW_NUMBER but is the only way I see as to not rely upon Ids
-- It is particulary challenging, we have to populate the TOTAL and detailed_price_item JSON,
-- For each accommodation we have to query the rates 
WITH users_data AS (
  SELECT
    app_user_id,
    ROW_NUMBER() OVER (ORDER BY app_user_id) as n
  FROM app_user
  WHERE role = 'Regular'
  ORDER BY app_user_id
),
available_accommodations AS (
  SELECT
    accommodation_id,
    accommodation_status,
    ROW_NUMBER() OVER (ORDER BY accommodation_status DESC) as n
  FROM accommodation
  WHERE accommodation_status != 'Draft'
  ORDER BY accommodation_status DESC
),
synthetic_reservations (
    accommodation_n,  	-- we will use this to join with users_data n
    user_n,				-- we will use this to join with available_accommodations n
    check_in,
    check_out,
    reservation_status
) AS (
    VALUES
        -- First reservation for each accommodation
        (1,  2, '2026-12-17', '2026-12-20', 'Confirmed'),		-- 1, 2 are the ROW_NUMBER, I cannot use accommodation_id or user_Id to join this data since IDs could be different from database system
        (2,  3, '2026-12-18', '2026-12-22', 'Confirmed'),
        (3,  4, '2026-12-19', '2026-12-21', 'Pending'),
        (4,  6, '2026-12-20', '2026-12-24', 'Confirmed'),
        (5,  8, '2026-12-18', '2026-12-21', 'Confirmed'),
        (6,  9, '2026-12-19', '2026-12-22', 'Pending'),
        (7, 10, '2026-12-21', '2026-12-24', 'Confirmed'),
        (8, 12, '2026-12-22', '2026-12-25', 'Confirmed'),
        (9, 13, '2026-12-17', '2026-12-19', 'Pending'),
        (10,14, '2026-12-20', '2026-12-23', 'Confirmed'),
        (11,15, '2026-12-19', '2026-12-22', 'Confirmed'),
        (12,16, '2026-12-21', '2026-12-24', 'Pending'),
        (13,17, '2026-12-22', '2026-12-26', 'Confirmed'),
        (14,18, '2026-12-18', '2026-12-22', 'Confirmed'),
        (15,19, '2026-12-20', '2026-12-24', 'Pending'),
        (16,20, '2026-12-23', '2026-12-27', 'Confirmed'),


        -- Second reservation for selected accommodations
        (1, 13, '2026-12-28', '2026-12-30', 'Confirmed'),
        (2, 14, '2026-12-29', '2027-01-02', 'Pending'),
        (3, 15, '2026-12-27', '2026-12-30', 'Confirmed'),
        (4, 16, '2026-12-29', '2027-01-02', 'Confirmed'),
        (5, 17, '2026-12-29', '2026-12-31', 'Pending'),
        (6, 18, '2026-12-28', '2026-12-31', 'Confirmed'),
        (7, 19, '2026-12-28', '2026-12-30', 'Confirmed'),--
        (8, 20, '2026-12-29', '2027-01-03', 'Pending'),
        
        -- Special Rates Dates   
        (1, 19, '2027-10-01', '2027-10-05', 'Confirmed'),	-- This two dates should intersect with special rates for their accommodation id
        (2, 20, '2027-10-02', '2027-10-03', 'Pending')	
        
),
-- This CTE will help us to stop using from now on the "n" column, and now expose only the accommodation_id and app_user_id
-- FROM NOW ON WE DO NOT NEED ANYMORE THE n COLUMNS, we have joined the syntetic data with users and accomodation not using their IDs.
-- WE SOULD NOW USE accommodation_id and app_user_id to continue with the joins otherwise we could have skeew information (that happened xD)
joined_users_accommodations_with_synthetic_reservations AS (
	SELECT 
		u.app_user_id,
		aa.accommodation_id,
		res.check_in,
    	res.check_out,
    	res.reservation_status,
    	res.accommodation_n,
    	res.user_n
	FROM synthetic_reservations res
	JOIN users_data u ON u.n = res.user_n
	JOIN available_accommodations aa ON aa.n = res.accommodation_n
	ORDER BY res.accommodation_n 
),
queried_accommodation_rate AS (
	SELECT
		aa.accommodation_id,
		r.price,
		r.rate_type,
		r.valid_from,
		r.valid_to,
		r.rate_id
	FROM rate r
	JOIN available_accommodations aa ON aa.accommodation_id = r.accommodation_id 
),
-- How many nights per reservation, we want also to get the day of the week to discern between weekend reservation = {1, 2... 7}.
-- Then for each reservation, we use the check_in and check_out to generate a series, that means for each interval we get a number of records
-- matching the nights between the check_in and check_out. This will help us to know which rate should appy for each night
get_nights_per_reservation AS (
	SELECT
		accommodation_id,
		app_user_id,
		night::date AS stay_date,
		EXTRACT(ISODOW FROM night) AS day_of_week
	FROM joined_users_accommodations_with_synthetic_reservations res
	CROSS JOIN LATERAL generate_series(					-- Use the check_in and check_out to create a series with 1 day as interval
		res.check_in::timestamp,
		res.check_out::timestamp - INTERVAL '1 day',
		INTERVAL '1 day'
	) AS nights(night)
),
-- We have to get from the reservation which is special
-- Which is weekend, and lastly standard
-- With the Case statements we can asign and honor the hierarchy of Standar > Weekend > Standar
-- If a date is Special but also weekend then Special is used
get_rate_type_per_night_reservation AS (
	SELECT
		nights.accommodation_id,
		nights.app_user_id,
		qar.rate_id,
		nights.stay_date,
		nights.day_of_week,
		CASE
			WHEN qar.rate_type = 'Special'		
				AND nights.stay_date::DATE >= qar.valid_from
				AND nights.stay_date::DATE < qar.valid_to			--Half open interval [valid_from, valid_to)
				THEN 'Special'
			ELSE CASE
					WHEN qar.rate_type = 'Weekend'					--If the accommodation has a rate of Weekend
						AND nights.day_of_week IN (6, 7)		-- And the night is weekend 6-7 then apply Weekend Rate
						THEN 'Weekend'
						ELSE 'Standard'
				END
		END AS rate_type
	FROM get_nights_per_reservation nights
	JOIN queried_accommodation_rate qar ON nights.accommodation_id = qar.accommodation_id
)



SELECT * FROM get_rate_type_per_night_reservation;