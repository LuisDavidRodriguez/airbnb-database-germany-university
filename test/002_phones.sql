-- TESTS: phone
DO $$
BEGIN

	-- TEST 01
	-- Scenario: Attempt to register a phone to a not existing user_id
	-- Expected result: SQL Error [23503]: ERROR: insert or update on table "phone" violates foreign key constraint "fk_user_id"
	BEGIN
	
		INSERT INTO phone (app_user_id, phone_number, is_primary)
		VALUES 
			(10005, '+525500000001', FALSE);
		
		-- This line shouldn't be reached by the postgree engine.
		RAISE EXCEPTION 'TEST 01 FAILED: repeated phone number was accepted';
			
		EXCEPTION
			WHEN foreign_key_violation THEN 
				RAISE NOTICE 'TEST 01 PASSED: Foreign Key violation rejected (23503)';
	END;

	-- TEST 02
	-- Scenario: Attempt to register a one more phone with is_primary= TRUE
	-- Expected result: Partial index violation SQL Error [23505]: ERROR: duplicate key value violates unique constraint "uq_phone_primary"
	BEGIN
	
		INSERT INTO phone (app_user_id, phone_number, is_primary)
		VALUES 
			(1, '+525500000051', TRUE);
		
		-- This line shouldn't be reached by the postgree engine.
		RAISE EXCEPTION 'TEST 02 FAILED: another is_primary phone was accepted';
			
		EXCEPTION
			WHEN unique_violation THEN 
				RAISE NOTICE 'TEST 02 PASSED: Duplicate is primary rejected (23505)';
	END;
	-- TEST 03
	-- Scenario: Attempt to register an existing phone number
	-- Expected result: SQL Error [23505]: ERROR: duplicate key value violates unique constraint "uq_phone_user_number"
	BEGIN
	
		INSERT INTO phone (app_user_id, phone_number, is_primary)
		VALUES 
			(1, '+525500000001', FALSE);
		
		-- This line shouldn't be reached by the postgree engine.
		RAISE EXCEPTION 'TEST 03 FAILED: repeated phone number was accepted';
			
		EXCEPTION
			WHEN unique_violation THEN 
				RAISE NOTICE 'TEST 03 PASSED: Duplicate Phone number for the same user rejected (23505)';
	END;
END;
$$;

-- TEST 04: phone
-- Scenario: Successful insertion of a phone number
-- Expected result: New record inserted
BEGIN TRANSACTION;
	INSERT INTO phone (app_user_id, phone_number, is_primary)
		VALUES 
			(1, '+525500000051', FALSE)
	RETURNING *;
ROLLBACK;