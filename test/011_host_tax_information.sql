-- Validate one-to-many relationship
SELECT
	ht.host_tax_information_id,
	ht.tax_identification_number,
	au.email,
	au.name,
	au.app_user_id
FROM host_tax_information ht
JOIN app_user au ON ht.app_user_id = au.app_user_id;

-- TESTS: phone
DO $$
BEGIN

	-- TEST 01
	-- Scenario: Attempt to register a tax_information to a not existing user_id
	-- Expected result: insert or update on table "host_tax_information" violates foreign key constraint "fk_app_user" (23503)
	BEGIN
	
		INSERT INTO host_tax_information (tax_identification_number, app_user_id)
		VALUES 
			('TESTINFO', 1005);
		
		-- This line shouldn't be reached by the postgree engine.
		RAISE EXCEPTION 'TEST 01 FAILED: invalid user_id was accepted';
			
		EXCEPTION
			WHEN foreign_key_violation THEN 
				RAISE NOTICE 'TEST 01 PASSED: % (%)', SQLERRM, SQLSTATE;
	END;

	-- TEST 02
	-- Scenario: Attempt to add one more tax_information to a user with one already existing.
	-- Expected result: duplicate key value violates unique constraint "host_tax_information_app_user_id_key" (23505)
	BEGIN
	
		INSERT INTO host_tax_information (tax_identification_number, app_user_id)
		VALUES 
			('TESTINFO', 1);
		
		-- This line shouldn't be reached by the postgree engine.
		RAISE EXCEPTION 'TEST 02 FAILED: another is_primary account was accepted';
			
		EXCEPTION
			WHEN unique_violation THEN 
				RAISE NOTICE 'TEST 02 PASSED: % (%)', SQLERRM, SQLSTATE;
	END;
END;
$$;

-- TEST 04: Add tax info
-- Scenario: Successful insertion of a tax_information after deleting a tax_information to avoid uniqueness conflict
-- Expected result: New record inserted
BEGIN TRANSACTION;

	WITH deleted_record AS (
		DELETE FROM host_tax_information
		WHERE app_user_id = (
			SELECT app_user_id 
			FROM host_tax_information
			LIMIT 1
		)
		RETURNING app_user_id
	)
	INSERT INTO host_tax_information(tax_identification_number, app_user_id)
	SELECT 'TESTINFO', app_user_id
	FROM deleted_record
	RETURNING *;
ROLLBACK;