-- Validate insertion and Joined Table hierarchy
-- SELECT
-- 	a.address_id,
-- 	a.street,
-- 	a.country,
-- 	x.accommodation_id,
-- 	x.name,
-- 	x.size_square_meters,
-- 	aa.latitude,
-- 	aa.longitude,
-- 	aa.address_references
-- FROM address a
-- JOIN accommodation_address aa ON a.address_id = aa.address_id
-- JOIN accommodation x ON x.accommodation_id = aa.accommodation_id;

DO $$
BEGIN

	-- TEST 01
	-- Scenario: Attempt to register an accommodation_address with referential intregrity violation
	-- Expected result: Insertion fails
	BEGIN
	
		INSERT INTO accommodation_address (address_id, accommodation_id, latitude, longitude)
		VALUES 
			(15, 50005, '19.5158', '-100.325');
		
		RAISE EXCEPTION 'TEST 01 FAILED: record inserted';
			
		EXCEPTION
			WHEN foreign_key_violation THEN 
				RAISE NOTICE 'TEST 01 PASSED: % (%)', SQLERRM, SQLSTATE;
	END;
	
	-- TEST 02
	-- Scenario: Attempt to register an accommodation_address with referential intregrity violation in address_id
	-- Expected result: Insertion fails
	BEGIN
	
		INSERT INTO accommodation_address (address_id, accommodation_id, latitude, longitude)
		VALUES 
			(100, 500, '19.5158', '-100.325');
		
		RAISE EXCEPTION 'TEST 02 FAILED: record inserted';
			
		EXCEPTION
			WHEN foreign_key_violation THEN 
				RAISE NOTICE 'TEST 02 PASSED: % (%)', SQLERRM, SQLSTATE;
	END;
	
	-- TEST 03
	-- Scenario: Attempt to register an accommodation_address with belonging to one accommodation with address alreadyaccommodation a.
	-- Accommodation can only have 1 address
	-- Expected result: Insertion fails
	BEGIN
	
		INSERT INTO accommodation_address (address_id, accommodation_id, latitude, longitude)
		VALUES 
			(21, 5, '19.5158', '-100.325');
		
		RAISE EXCEPTION 'TEST 03 FAILED: record inserted';
			
		EXCEPTION
			WHEN unique_violation THEN 
				RAISE NOTICE 'TEST 03 PASSED: % (%)', SQLERRM, SQLSTATE;
	END;
	
	-- TEST 04
	-- Scenario: Attempt to register an out-of-bounds latitude
	-- Expected result: Insertion fails
	BEGIN
	
		INSERT INTO accommodation_address (address_id, accommodation_id, latitude, longitude)
		VALUES 
			(21, 5, '98.5158', '-100.325');
		
		RAISE EXCEPTION 'TEST 04 FAILED: record inserted';
			
		EXCEPTION
			WHEN check_violation THEN 
				RAISE NOTICE 'TEST 04 PASSED: % (%)', SQLERRM, SQLSTATE;
	END;
	
	-- TEST 05
	-- Scenario: Attempt to register an out-of-bounds longitude
	-- Expected result: Insertion fails
	BEGIN
	
		INSERT INTO accommodation_address (address_id, accommodation_id, latitude, longitude)
		VALUES 
			(21, 5, '19.5158', '-500.325');
		
		RAISE EXCEPTION 'TEST 05 FAILED: record inserted';
			
		EXCEPTION
			WHEN check_violation THEN 
				RAISE NOTICE 'TEST 05 PASSED: % (%)', SQLERRM, SQLSTATE;
	END;
	

END;
$$;

-- TEST 06 
-- We have to add 3 an accommodation and an address to test the correct insertion of accommodation address
-- Scenario Successful insertion
-- Expected result: New record inserted
BEGIN TRANSACTION;
	INSERT INTO accommodation (accommodation_id , app_user_id, name, description, size_square_meters, rooms_count, beds_count, bathroom_count, floor, accommodation_status)
		VALUES 
			(80, 5, 'Test name', 'test_description', 1, 1, 1, 1, 1, 'Published');

	INSERT INTO address (address_id, street, neighborhood, city, postal_code, state, country)
		VALUES 
			(50,'Test street', 'Test neighborhood', 'Test city', '50000', 'Test state', 'Test country');

	INSERT INTO accommodation_address (accommodation_id, address_id , latitude, longitude)
		VALUES 
			(80, 50, '19.5158', '-100.325')	
	RETURNING *;
ROLLBACK;