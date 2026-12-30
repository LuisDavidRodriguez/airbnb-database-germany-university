-- To populate the many to many relationship between accommodation and amenity
-- I'll select all the accommodations Ids
-- I'm going to try to create a random number from 1 to 8 (I think an accommodation haiving at most 8 accommodation can be a good representation, nevertheless that is
-- the good part of this approach, by changing just that 8 to 12 or 15 or even 20 we can populate dynamically the amenities per property)
-- I want to use this number to produce a Cartesian expansion
-- in such a way that each accommodation can have from 1 to 8 amenities.
-- Then I would need another random from 1 to the COUNT(*) of amenities to select which amenity to add, this random should be rejected if is aleready added (how to do this agrr)
-- **IMPORTANT** SINCE THIS IS RANDOM, WHEN THE DATA IS SEEDED IN ANOTHER SYSTEM, THE AMENITIES WON'T BE DETERMINISTICALLY INSERTED,
-- THEREFORE MY PROFESSOR COULD SEE DIFFERENT AMENITIES PER ACCOMMODATION

WITH accommodation_data AS (
	SELECT
		accommodation_id,
		ROW_NUMBER() OVER (ORDER BY accommodation_id) AS n,
		FLOOR((RANDOM()) * 8 + 1)::INT AS random_number_of_amenities
	FROM accommodation
),
-- woaa this is so smart, instead of generating again another random from 1 to 20 to select the amenity which would potentially complicate when duplicated randoms are created
-- we can simply select the amenities relationship but sort by RANDOM(), and finally limit by the random_number_of_amenities
-- If an accommodation with id=6 has a random_number_of_amenities = 3, 
-- This will limit the randomly ordered amenities to 3,
-- and the CROSS JOIN expand it to 1 * 3 = 3 records with id=6 and 1 amenity id
-- Effecively producing what we wanted, assign a Random_number_of_amenities to each accommodation without declaring a specific VALUES list and not relying on the ids to be sequencial
-- or the total quantity of ammenities or accommodation to be fixed at 20, this should work even if the accommodation count is 20 50 100 or the amenities are 20 50 80 etc.
cartesian_expansion_random_number_of_amenities AS (
	SELECT
		a.accommodation_id,
		am.amenity_id
	FROM accommodation_data a
	CROSS JOIN LATERAL (					--LATERAL allows the right-hand expresion to reference values from the current row on the left
		SELECT amenity_id
		FROM amenity
		ORDER BY RANDOM()
		LIMIT a.random_number_of_amenities
	) am
	ORDER BY a.accommodation_id
)
INSERT INTO accommodation_amenity(
	accommodation_id,
	amenity_id
)
SELECT
	accommodation_id,
	amenity_id
FROM cartesian_expansion_random_number_of_amenities;

--SELECT * FROM accommodation_amenity;