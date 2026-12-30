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
		-- After testing with a completly different seeded system I remember and see my error xD
		-- Because the Amentity is seeded randomly this test fails whenever the data base is seeded in a new system
		-- We cannot rely on IDs we need to select from the data the first item and attempt to add it again
		WITH already_inserted_accommodation_amenity AS (
			SELECT
				accommodation_id,
				amenity_id
			FROM accommodation_amenity
			LIMIT 1
		)
		-- Attempt to insert a duplicated amenity
		INSERT INTO accommodation_amenity (accommodation_id, amenity_id)
		SELECT
			accommodation_id,
			amenity_id
		FROM already_inserted_accommodation_amenity;	-- This CTE should contain an amenity already inserted
		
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

		-- After testing with a completly different seeded system I remember and see my error xD
		-- Because the Amentity is seeded randomly this test fails whenever the data base is seeded in a new system
		-- We cannot rely on IDs we need to select the amenity which is not added to accommodation 6 already
		WITH available_amenity_for_accommodation_6 AS (
			SELECT
				6 AS accommodation_id,
				amenity_id
			FROM amenity a
			WHERE NOT EXISTS (
				SELECT
					amenity_id
				FROM accommodation_amenity aa
				WHERE aa.accommodation_id = 6
				AND a.amenity_id = aa.amenity_id 
			)
			LIMIT 1
		)

	INSERT INTO accommodation_amenity (accommodation_id, amenity_id) 
	SELECT
		accommodation_id,
		amenity_id
	FROM available_amenity_for_accommodation_6		-- This CTE should contain 1 amenity not already added, therefore should succeed
	RETURNING *;

ROLLBACK;
