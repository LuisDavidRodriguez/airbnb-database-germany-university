-- TESTS: app_user
DO $$
BEGIN
	-- TEST 01
	-- Scenario: Attempt to register a user with a duplicate email address
	-- Expected result: unique_violation
	BEGIN
	
		INSERT INTO app_user (name, last_name, date_of_birth, email, is_email_verified, "role", profile_picture, password_hash)
		VALUES 
			('test_name', 'test_last_name', '2000-01-11', 'test.user11@example.com', FALSE, 'Regular', NULL, 'placeholder_hash');
		
		-- This line shouldn't be reached by the postgree engine.
		RAISE EXCEPTION 'TEST 01 FAILED: Duplicate email was accepted';
			
		EXCEPTION
			WHEN unique_violation THEN 
				RAISE NOTICE 'TEST 01 PASSED: Duplicate email rejected (23505)';
	END;
		-- TEST 02
		-- Scenario: Attempt to insert a user with an invalid role
		-- Expected result: SQL Error [23514]: ERROR: new row for relation "app_user" violates check constraint 
	BEGIN
	
		INSERT INTO app_user (name, last_name, date_of_birth, email, is_email_verified, "role", profile_picture, password_hash)
		VALUES 
			('test_name', 'test_last_name', '2000-01-11', 'valid_email@example.com', FALSE, 'Reeegular', NULL, 'placeholder_hash');
		
		-- This line shouldn't be reached by the postgree engine.
		RAISE EXCEPTION 'TEST 02 FAILED: invalid role was accepted';
			
		EXCEPTION
			WHEN check_violation THEN 
				RAISE NOTICE 'TEST 02 PASSED: Invalid role rejected (23514)';
	END;
END;
$$;

-- TEST 03: app_user
-- Scenario: Successful insertion of a valid user
-- Expected result: New record inserted
BEGIN TRANSACTION;
	INSERT INTO app_user (name, last_name, date_of_birth, email, is_email_verified, "role", profile_picture, password_hash)
	VALUES 
		('test_name', 'test_last_name', '2000-01-11', 'valid_email@example.com', FALSE, 'Regular', NULL, 'placeholder_hash')
	RETURNING *;
ROLLBACK;