-- Validate one-to-many relationship
-- SELECT
-- 	ac."name",
-- 	ab.*
-- FROM availability_block ab
-- JOIN accommodation ac ON ab.accommodation_id = ac.accommodation_id;

DO $$
BEGIN

	-- TEST 01
	-- Scenario: Validate the primary key constraint. amenity_id doesn't exists
	-- Expected result: insert or update on table "availability_block" violates foreign key constraint "fk_accommodation_id" (23503)
	BEGIN
	
		INSERT INTO availability_block (accommodation_id, valid_from, valid_to,	comments)
		VALUES (1005, '2025-10-1', '2025-10-5', 'Maintenance');
		
		-- This line shouldn't be reached by the postgree engine.
		RAISE EXCEPTION 'TEST 01 FAILED';
			
		EXCEPTION
			WHEN foreign_key_violation THEN 
				RAISE NOTICE 'TEST 01 PASSED: % (%)', SQLERRM, SQLSTATE;
	END;
	
	-- TEST 02
	-- Scenario: Validate the date range constraint.
	-- Date ranges where valid_to <= valid_from must be rejected.
	-- Expected result: new row for relation "availability_block" violates check constraint "ck_valid_to_greater_than_valid_from" (23514)
	BEGIN
	
		INSERT INTO availability_block (accommodation_id, valid_from, valid_to,	comments)
		VALUES (6, '2025-10-5', '2025-10-1', 'Maintenance');
		
		-- This line shouldn't be reached by the postgree engine.
		RAISE EXCEPTION 'TEST 02 FAILED';
			
		EXCEPTION
			WHEN check_violation THEN 
				RAISE NOTICE 'TEST 02 PASSED: % (%)', SQLERRM, SQLSTATE;
	END;	
	
END;
$$;

-- TEST 03
-- Scenario: Verify successful insertion.
-- Expected result: If valid_from is omitted, it must default to CURRENT_DATE.
BEGIN TRANSACTION;

	INSERT INTO availability_block (accommodation_id, valid_to,	comments)
		VALUES (6,'2027-10-1', 'Maintenance')
	RETURNING *;

ROLLBACK;