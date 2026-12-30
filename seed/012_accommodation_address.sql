-- Use the accommodation relationship to extract the accommodation_id and JOIN each synthetic address VALUE
-- To comply our Joined table inheritance, we have to use the previously inserted accommodation addresses
-- However we have already some addresses assigned to users, I'll get the available addresses with a LEFT JOIN with user_address and select those with app_user_id as NULL
-- Then add the accommodation_address using address_id

WITH accommodation_data AS (
  SELECT
    accommodation_id,
    name,
    ROW_NUMBER() OVER (ORDER BY accommodation_id) as n
  FROM accommodation
  WHERE parent_accommodation_id IS NULL				-- We Dont want children accommodation.
  ORDER BY accommodation_id
),
available_addresses AS (
	SELECT 
		a.address_id,
		a.country,
		a.number_ext,
		au.app_user_id,
		ROW_NUMBER() OVER (ORDER BY a.address_id) AS n
	FROM address a
	LEFT JOIN user_address au ON a.address_id = au.address_id
	WHERE app_user_id IS NULL								-- We only want available addresses
),
-- It had been beeter if I had added the accommodation addresses at the same time with the parent address, but now we created this address mapping, using the property name and the ext_number to sync the references 
synthetic_accommodation_address (
    n,
    accommodation_name,
    address_number,
    latitude,
    longitude,
    address_references
) AS (
    VALUES
        -- Mexico
        (1, 'Lakeside Cabin', '2001', 19.1945, -100.1320, 'Near Valle de Bravo lake'),
        (2, 'Avandaro Forest Retreat', '2002', 19.1600, -100.1600, 'Surrounded by forests in Avandaro'),
        (3, 'Colonial Garden House', '2003', 20.9144, -100.7452, 'Walking distance from the historic center'),
        (4, 'Ocean View Apartment', '2004', 20.6534, -105.2253, 'Near the beach and restaurants'),
        (5, 'Caribbean Family Villa', '2005', 21.1619, -86.8515, 'Close to Cancun beaches and attractions'),
        (6, 'Merida Historic Home', '2006', 20.9674, -89.5926, 'Near Merida historic downtown'),

        -- France
        (7, 'Paris Marais Studio', '2007', 48.8566, 2.3522, 'Located in the Marais district'),
        (8, 'Lyon Riverside Loft', '2008', 45.7640, 4.8357, 'Close to the Rhone river'),
        (9, 'Marseille Port Apartment', '2009', 43.2965, 5.3698, 'Walking distance from the Old Port'),
        (10, 'Alsace Wine Route Cottage', '2010', 48.0794, 7.3585, 'Near the Alsace wine route'),

        -- Germany
        (11, 'Berlin Urban Loft', '2011', 52.5200, 13.4050, 'Near Kreuzberg cafes and restaurants'),
        (12, 'Heidelberg Old Town Flat', '2012', 49.3988, 8.6724, 'Near Heidelberg University'),
        (13, 'Munich City Apartment', '2013', 48.1351, 11.5820, 'Convenient access to public transportation'),
        (14, 'Hamburg Harbor Residence', '2014', 53.5511, 9.9937, 'Close to Hamburg harbor'),

        -- Spain
        (15, 'Barcelona Modernist Flat', '2015', 41.3874, 2.1686, 'Located in the Eixample district'),
        (16, 'Madrid Central Studio', '2016', 40.4168, -3.7038, 'Walking distance from central Madrid'),

        -- Italy
        (17, 'Florence Renaissance Apartment', '2017', 43.7696, 11.2558, 'Near Florence historic attractions'),
        (18, 'Rome Trastevere Retreat', '2018', 41.9028, 12.4964, 'Close to Trastevere restaurants'),

        -- United States
        (19, 'Denver Mountain View Home', '2019', 39.7392, -104.9903, 'Mountain views near downtown Denver'),
        (20, 'Miami Beach Getaway', '2020', 25.7907, -80.1300, 'Walking distance from Miami Beach')
)
INSERT INTO accommodation_address(
	address_id,
	accommodation_id,
	latitude,
	longitude,
	address_references
)
SELECT
	ad.address_id,
	a.accommodation_id,
	s.latitude,
	s.longitude,
	s.address_references
FROM synthetic_accommodation_address s
JOIN accommodation_data a ON a.name = s.accommodation_name
JOIN available_addresses ad ON ad.number_ext = s.address_number;

-- Commented to not flood the PowerShell console
-- Validate insertion and Joined Table hierarchy
-- SELECT
-- 	a.address_id,
-- 	a.street,
-- 	a.country,
-- 	aa.accommodation_id,
-- 	aa.latitude,
-- 	aa.longitude,
-- 	aa.address_references
-- FROM address a
-- JOIN accommodation_address aa ON a.address_id = aa.address_id;

