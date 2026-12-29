-- Validate one-to-many relationship
-- SELECT
-- 	aa.*,
-- 	a."name",
-- 	am."name"
-- FROM accommodation_amenity aa
-- JOIN accommodation a ON aa.accommodation_id = a.accommodation_id
-- JOIN amenity am ON aa.amenity_id = am.amenity_id;

DO $$
BEGIN

	-- TEST 01
	-- Scenario: Validate the primary key constraint. accommodation_id doesn't exists
	-- Expected result: insert or update on table "accommodation_amenity" violates foreign key constraint "fk_accommodation_id" (23503)
	BEGIN
	
		INSERT INTO accommodation_amenity (accommodation_id, amenity_id)
		VALUES 
			(1000, 2);
		
		-- This line shouldn't be reached by the postgree engine.
		RAISE EXCEPTION 'TEST 01 FAILED';
			
		EXCEPTION
			WHEN foreign_key_violation THEN 
				RAISE NOTICE 'TEST 01 PASSED: % (%)', SQLERRM, SQLSTATE;
	END;
	
	-- TEST 02
	-- Scenario: Validate the primary key constraint. amenity_id doesn't exists
	-- Expected result: insert or update on table "accommodation_amenity" violates foreign key constraint "fk_amenity_id" (23503)
	BEGIN
	
		INSERT INTO accommodation_amenity (accommodation_id, amenity_id)
		VALUES 
			(6, 1000);
		
		-- This line shouldn't be reached by the postgree engine.
		RAISE EXCEPTION 'TEST 02 FAILED';
			
		EXCEPTION
			WHEN foreign_key_violation THEN 
				RAISE NOTICE 'TEST 02 PASSED: % (%)', SQLERRM, SQLSTATE;
	END;	
	
	-- TEST 03
	-- Scenario: Validate the composite primary key, Uniqueness of the Composite Primary key, for accommodation 6 accommodation 13 already exists
	-- Expected result: duplicate key value violates unique constraint "accommodation_amenity_pkey" (23505)
	BEGIN
	
		INSERT INTO accommodation_amenity (accommodation_id, amenity_id)
		VALUES 
			(6, 13);
		
		-- This line shouldn't be reached by the postgree engine.
		RAISE EXCEPTION 'TEST 03 FAILED';
			
		EXCEPTION
			WHEN unique_violation THEN 
				RAISE NOTICE 'TEST 03 PASSED: % (%)', SQLERRM, SQLSTATE;
	END;

END;
$$;

-- TEST 04
-- Scenario: Verify successful insertion.
-- Expected result: A valid, previously unregistered combination must be successfully inserted.
BEGIN TRANSACTION;

	INSERT INTO accommodation_amenity (accommodation_id, amenity_id)
		VALUES 
			(6, 2) --Accommodation 6 doesn't have amenity 2
	RETURNING *;

ROLLBACK;
