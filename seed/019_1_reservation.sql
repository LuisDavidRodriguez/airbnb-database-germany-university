-- For this seeding,
-- we need 2 FK an accommodation_id and a guest_id
-- I think I'll get the accommodation availables not drafts, then using n we will join them using synthetic data
-- I'd like also to add some reservations to the properties which are inactive
-- For drfts I'm not going to add reservations.
-- How to assign them to the users?
-- we would need to get the app_users limit them to 20 and again use ROW_NUMBER()
-- I know I Know I have relied to much in ROW_NUMBER but is the only way I see as to not rely upon Ids
-- It is particulary challenging, we have to populate the TOTAL and detailed_price_item JSON,
-- For each accommodation we have to query the rates I tried to do this in this seed file, but I'm reallizing I might be better off
-- Letting this file seed the reservation, and have an indepenedent file to extract those reservations and calculate the totals and rates!
-- This because would be better to have an reservation_ID ready.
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
    reservation_status,
    checked_in_at
) AS (
    VALUES
        -- First reservation for each accommodation
        (1,  2, '2026-12-17', '2026-12-20', 'Confirmed', NULL),		-- 1, 2 are the ROW_NUMBER, I cannot use accommodation_id or user_Id to join this data since IDs could be different from database system
        (2,  3, '2026-12-18', '2026-12-22', 'Confirmed', NULL),
        (3,  4, '2026-12-19', '2026-12-21', 'Pending', NULL),
        (4,  6, '2026-12-20', '2026-12-24', 'Confirmed', NULL),
        (5,  8, '2026-12-18', '2026-12-21', 'Confirmed', NULL),
        (6,  9, '2026-12-19', '2026-12-22', 'Pending', NULL),
        (7, 10, '2026-12-21', '2026-12-24', 'Confirmed', NULL),
        (8, 12, '2026-12-22', '2026-12-25', 'Confirmed', NULL),
        (9, 13, '2026-12-17', '2026-12-19', 'Pending', NULL),
        (10,14, '2026-12-20', '2026-12-23', 'Confirmed', NULL),
        (11,15, '2026-12-19', '2026-12-22', 'Confirmed', NULL),
        (12,16, '2026-12-21', '2026-12-24', 'Pending', NULL),
        (13,17, '2026-12-22', '2026-12-26', 'Confirmed', NULL),
        (14,18, '2026-12-18', '2026-12-22', 'Confirmed', NULL),
        (15,19, '2026-12-20', '2026-12-24', 'Pending', NULL),
        (16,20, '2026-12-23', '2026-12-27', 'Confirmed', NULL),

        -- Second reservation for selected accommodations
        (1, 13, '2026-12-28', '2026-12-30', 'Confirmed', NULL),
        (2, 14, '2026-12-29', '2027-01-02', 'Pending', NULL),
        (3, 15, '2026-12-27', '2026-12-30', 'Confirmed', NULL),
        (4, 16, '2026-12-29', '2027-01-02', 'Confirmed', NULL),
        (5, 17, '2026-12-29', '2026-12-31', 'Pending', NULL),
        (6, 18, '2026-12-28', '2026-12-31', 'Confirmed', NULL),
        (7, 19, '2026-12-28', '2026-12-30', 'Confirmed', NULL),--
        (8, 20, '2026-12-29', '2027-01-03', 'Pending', NULL),
        
        -- Special Rates Dates   
        (1, 19, '2027-10-01', '2027-10-05', 'Confirmed', NULL),	-- This two dates should intersect with special rates for their accommodation id
        (2, 20, '2027-10-02', '2027-10-03', 'Pending', NULL),
        
        -- Historical completed reservations
        -- Used to populate reviews, payments and payouts
        (1,   3, '2026-09-10', '2026-09-14', 'Completed', '2026-09-14'::TIMESTAMP + INTERVAL '24 hours'),
        (2,   4, '2026-09-15', '2026-09-18', 'Completed', '2026-09-18'::TIMESTAMP + INTERVAL '24 hours'),
        (3,   6, '2026-09-18', '2026-09-22', 'Completed', '2026-09-22'::TIMESTAMP + INTERVAL '24 hours'),
        (4,   8, '2026-09-24', '2026-09-28', 'Completed', '2026-09-28'::TIMESTAMP + INTERVAL '24 hours'),
        (5,   9, '2026-10-02', '2026-10-07', 'Completed', '2026-10-07'::TIMESTAMP + INTERVAL '24 hours'),
        (6,  10, '2026-10-09', '2026-10-12', 'Completed', '2026-10-12'::TIMESTAMP + INTERVAL '24 hours'),
        (7,  12, '2026-10-14', '2026-10-18', 'Completed', '2026-10-18'::TIMESTAMP + INTERVAL '24 hours'),
        (8,  13, '2026-10-21', '2026-10-25', 'Completed', '2026-10-25'::TIMESTAMP + INTERVAL '24 hours'),
        (9,  14, '2026-10-23', '2026-10-26', 'Completed', '2026-10-26'::TIMESTAMP + INTERVAL '24 hours'),
        (10, 15, '2026-11-01', '2026-11-05', 'Completed', '2026-11-05'::TIMESTAMP + INTERVAL '24 hours'),
        (11, 16, '2026-11-06', '2026-11-09', 'Completed', '2026-11-09'::TIMESTAMP + INTERVAL '24 hours'),
        (12, 17, '2026-11-12', '2026-11-16', 'Completed', '2026-11-16'::TIMESTAMP + INTERVAL '24 hours'),
        (13, 18, '2026-11-19', '2026-11-23', 'Completed', '2026-11-23'::TIMESTAMP + INTERVAL '24 hours'),
        (14, 19, '2026-11-25', '2026-11-29', 'Completed', '2026-11-29'::TIMESTAMP + INTERVAL '24 hours'),
        (15, 20, '2026-12-01', '2026-12-05', 'Completed', '2026-12-05'::TIMESTAMP + INTERVAL '24 hours'),
        (16,  2, '2026-12-04', '2026-12-08', 'Completed', '2026-12-08'::TIMESTAMP + INTERVAL '24 hours'),
        
        -- Additional historical reservations
        (1,  12, '2026-11-05', '2026-11-09', 'Completed', '2026-11-09'::TIMESTAMP + INTERVAL '24 hours'),
        (2,  13, '2026-11-13', '2026-11-17', 'Completed', '2026-11-17'::TIMESTAMP + INTERVAL '24 hours'),
        (3,  14, '2026-11-20', '2026-11-24', 'Completed', '2026-11-24'::TIMESTAMP + INTERVAL '24 hours'),
        (4,  15, '2026-12-09', '2026-12-13', 'Completed', '2026-12-13'::TIMESTAMP + INTERVAL '24 hours'),
        
        -- Cancelled reservations
        -- Used to test payments, cancellations and refunds
        (1,  16, '2026-11-20', '2026-11-24', 'Cancelled', NULL),
        (4,  12, '2026-12-01', '2026-12-04', 'Cancelled', NULL),
        (7,  15, '2026-12-15', '2026-12-19', 'Cancelled', NULL),
        (10,  8, '2026-12-20', '2026-12-23', 'Cancelled', NULL), -- This reservation will overlapp with a confirmed reservation, however the system should allow it because it is Cancelled. 
        (15,  3, '2026-12-26', '2026-12-30', 'Cancelled', NULL)  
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
    res.user_n,
    res.checked_in_at
	FROM synthetic_reservations res
	JOIN users_data u ON u.n = res.user_n
	JOIN available_accommodations aa ON aa.n = res.accommodation_n
	ORDER BY res.accommodation_n 
)

INSERT INTO reservation(
	guest_id,
	accommodation_id,
	check_in,
	check_out,
	total,
	detailed_price_items,
	reservation_status,
  checked_in_at
)
SELECT 
	app_user_id,
	accommodation_id,
	check_in::DATE,
	check_out::DATE,
	0.00 AS total,
	'{}'::JSONB AS detailed_price_items,
	reservation_status,
  checked_in_at
FROM joined_users_accommodations_with_synthetic_reservations;