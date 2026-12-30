-- Validate one-to-many relationship
-- SELECT *
-- FROM amenity;

DO $$
BEGIN

	-- TEST 01
	-- Scenario: Validate the primary key constraint.
	-- duplicate key value violates unique constraint "ammenity_pkey" (23505)
	BEGIN
	
		INSERT INTO amenity (amenity_id, name)
		VALUES 
			(1, 'TV');
		
		-- This line shouldn't be reached by the postgree engine.
		RAISE EXCEPTION 'TEST 01 FAILED';
			
		EXCEPTION
			WHEN unique_violation THEN 
				RAISE NOTICE 'TEST 01 PASSED: % (%)', SQLERRM, SQLSTATE;
	END;

	-- TEST 02
	-- Scenario: Validate the uniqueness of the amenity name:
	-- Expected result: duplicate key value violates unique constraint "ammenity_name_key" (23505)
	BEGIN
	
		INSERT INTO amenity (name)
		VALUES 
			('Wi-Fi');
		
		-- This line shouldn't be reached by the postgree engine.
		RAISE EXCEPTION 'TEST 02 FAILED';
			
		EXCEPTION
			WHEN unique_violation THEN 
				RAISE NOTICE 'TEST 02 PASSED: % (%)', SQLERRM, SQLSTATE;
	END;	

END;
$$;

-- TEST 03
-- Scenario: Validate the case-sensitive of the amenity name"
-- Expected result: Insertion should happen because Wi-Fi is different from WI_FI
BEGIN TRANSACTION;

	INSERT INTO amenity (name)
	VALUES 
		('WI-FI')
	RETURNING *;

ROLLBACK;

-- TEST 04
-- Scenario: Successful insertion
-- Expected result: Successful insertion of a new amenity.
BEGIN TRANSACTION;

	INSERT INTO amenity (name)
	VALUES 
		('Pool')
	RETURNING *;

ROLLBACK;