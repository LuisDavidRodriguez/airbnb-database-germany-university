WITH accommodation_data AS (
	SELECT
		accommodation_id,
		ROW_NUMBER() OVER (ORDER BY accommodation_id) AS n  -- We will use this generic sequential number to joint with the synthetic data
	FROM accommodation
),
synthetic_rates (
    n,
    price,
    rate_type,
    valid_from,
    valid_to
) AS (
    VALUES
        -- Accommodation 1
        (1, 120.00, 'Standard', NULL, NULL),
        (1, 150.00, 'Weekend', NULL, NULL),
        (1, 180.00, 'Special', '2027-10-01', '2027-10-08'),

        -- Accommodation 2
        (2, 180.00, 'Standard', NULL, NULL),
        (2, 220.00, 'Weekend', NULL, NULL),
        (2, 270.00, 'Special', '2027-10-01', '2027-10-08'),

        -- Accommodation 3
        (3, 210.00, 'Standard', NULL, NULL),
        (3, 260.00, 'Weekend', NULL, NULL),
        (3, 310.00, 'Special', '2027-10-01', '2027-10-08'),

        -- Accommodation 4
        (4, 110.00, 'Standard', NULL, NULL),
        (4, 140.00, 'Weekend', NULL, NULL),
        (4, 175.00, 'Special', '2027-10-01', '2027-10-08'),

        -- Accommodation 5
        (5, 300.00, 'Standard', NULL, NULL),
        (5, 360.00, 'Weekend', NULL, NULL),
        (5, 420.00, 'Special', '2027-10-01', '2027-10-08'),

        -- Accommodation 6
        (6, 190.00, 'Standard', NULL, NULL),
        (6, 230.00, 'Weekend', NULL, NULL),
        (6, 280.00, 'Special', '2027-10-01', '2027-10-08'),

        -- Accommodation 7
        (7, 90.00, 'Standard', NULL, NULL),
        (7, 115.00, 'Weekend', NULL, NULL),
        (7, 145.00, 'Special', '2027-10-01', '2027-10-08'),

        -- Accommodation 8
        (8, 125.00, 'Standard', NULL, NULL),
        (8, 155.00, 'Weekend', NULL, NULL),
        (8, 185.00, 'Special', '2027-10-01', '2027-10-08'),

        -- Accommodation 9
        (9, 140.00, 'Standard', NULL, NULL),
        (9, 175.00, 'Weekend', NULL, NULL),
        (9, 210.00, 'Special', '2027-10-01', '2027-10-08'),

        -- Accommodation 10
        (10, 160.00, 'Standard', NULL, NULL),
        (10, 195.00, 'Weekend', NULL, NULL),
        (10, 240.00, 'Special', '2027-10-01', '2027-10-08'),

        -- Accommodation 11
        (11, 135.00, 'Standard', NULL, NULL),
        (11, 165.00, 'Weekend', NULL, NULL),
        (11, 200.00, 'Special', '2027-10-01', '2027-10-08'),

        -- Accommodation 12
        (12, 120.00, 'Standard', NULL, NULL),
        (12, 150.00, 'Weekend', NULL, NULL),
        (12, 180.00, 'Special', '2027-10-01', '2027-10-08'),

        -- Accommodation 13
        (13, 180.00, 'Standard', NULL, NULL),
        (13, 215.00, 'Weekend', NULL, NULL),
        (13, 260.00, 'Special', '2027-10-01', '2027-10-08'),

        -- Accommodation 14
        (14, 220.00, 'Standard', NULL, NULL),
        (14, 270.00, 'Weekend', NULL, NULL),
        (14, 325.00, 'Special', '2027-10-01', '2027-10-08'),

        -- Accommodation 15
        (15, 145.00, 'Standard', NULL, NULL),
        (15, 180.00, 'Weekend', NULL, NULL),
        (15, 220.00, 'Special', '2027-10-01', '2027-10-08'),

        -- Accommodation 16
        (16, 95.00, 'Standard', NULL, NULL),
        (16, 125.00, 'Weekend', NULL, NULL),
        (16, 155.00, 'Special', '2027-10-01', '2027-10-08'),

        -- Accommodation 17
        (17, 130.00, 'Standard', NULL, NULL),
        (17, 160.00, 'Weekend', NULL, NULL),
        (17, 195.00, 'Special', '2027-10-01', '2027-10-08'),

        -- Accommodation 18
        (18, 115.00, 'Standard', NULL, NULL),
        (18, 145.00, 'Weekend', NULL, NULL),
        (18, 175.00, 'Special', '2027-10-01', '2027-10-08'),

        -- Accommodation 19
        (19, 250.00, 'Standard', NULL, NULL),
        (19, 300.00, 'Weekend', NULL, NULL),
        (19, 365.00, 'Special', '2027-10-01', '2027-10-08'),

        -- Accommodation 20
        (20, 175.00, 'Standard', NULL, NULL),
        (20, 210.00, 'Weekend', NULL, NULL),
        (20, 255.00, 'Special', '2027-10-01', '2027-10-08')
)
INSERT INTO rate (
	price,
	rate_type,
	accommodation_id,
	valid_from,
	valid_to
)
SELECT 
	s.price,
	s.rate_type,
	a.accommodation_id,
	s.valid_from::DATE AS valid_from,
	s.valid_to::DATE AS valid_to
FROM accommodation_data a
JOIN synthetic_rates s ON a.n = s.n; 

-- Verify the insertion
-- SELECT * FROM rate ORDER BY accommodation_id;
-- Commented to not flood the PowerShell console