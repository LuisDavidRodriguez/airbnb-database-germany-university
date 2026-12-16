SELECT
	u.name,
	a.country,
	a.number_ext,
	a.street,
	user_address.alias,
	user_address.address_notes,
	user_address.address_id,
	user_address.app_user_id
FROM user_address
JOIN app_user u ON u.app_user_id = user_address.app_user_id
JOIN address a ON a.address_id  = user_address.address_id;

-- TESTS: user_address
DO $$
BEGIN

	-- TEST 01
	-- Scenario: Attempt to register an user_address with referential intregrity violation in app_user_id
	-- Expected result:
	-- SQL Error [23503]: ERROR: insert or update on table "user_address" violates foreign key constraint "fk_app_user_id"
	-- Detail: Key (app_user_id)=(50005) is not present in table "app_user".
	BEGIN
	
		INSERT INTO user_address (address_id, app_user_id, alias, address_notes)
		VALUES 
			(21, 50005, 'Test Alias', 'Test Notes');
		
		-- This line shouldn't be reached by the postgree engine.
		RAISE EXCEPTION 'TEST 01 FAILED: record inserted with nonexisting app_user_id';
			
		EXCEPTION
			WHEN foreign_key_violation THEN 
				RAISE NOTICE 'TEST 01 PASSED: ERROR: insert or update on table "user_address" violates foreign key constraint "fk_app_user_id" (23503)';
	END;
	
	-- TEST 02
	-- Scenario: Attempt to register an user_address with referential intregrity violation in address
	-- Expected result:
	-- SQL Error [23503]: ERROR: insert or update on table "user_address" violates foreign key constraint "fk_parent_address"
  	-- Detail: Key (address_id)=(500) is not present in table "address".
	BEGIN
	
		INSERT INTO user_address (address_id, app_user_id, alias, address_notes)
		VALUES 
			(500, 5, 'Test Alias', 'Test Notes');
		
		-- This line shouldn't be reached by the postgree engine.
		RAISE EXCEPTION 'TEST 02 FAILED: record inserted with nonexisting address_id';
			
		EXCEPTION
			WHEN foreign_key_violation THEN 
				RAISE NOTICE 'TEST 02 PASSED: ERROR: insert or update on table "user_address" violates foreign key constraint "fk_parent_address" (23503)';
	END;
END;
$$;

-- TEST 03 
-- Scenario Successful insertion
-- Expected result: New record inserted
BEGIN TRANSACTION;
	INSERT INTO user_address (address_id, app_user_id, alias, address_notes)
		VALUES 
			(21, 20, 'Test Alias', 'Test Notes')	-- Address 21 exists and user 20 exists
	RETURNING *;
ROLLBACK;