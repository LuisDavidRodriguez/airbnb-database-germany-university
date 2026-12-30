-- Validate one-to-many relationship
-- SELECT
-- 	ha.app_user_id,
-- 	t.host_application_id,
-- 	t.application_event,
-- 	t.authorization_event,
-- 	ha.application_date,
-- 	t.occurred_at,
-- 	au."name",
-- 	au.email
-- FROM host_application_trail t
-- JOIN host_application ha ON ha.host_application_id = t.host_application_id
-- JOIN app_user au ON ha.app_user_id = au.app_user_id;

DO $$
BEGIN

	-- TEST 01
	-- Scenario: Attempt to register to a nonexistent host_application_id 
	-- Expected result: Insertion fails
	-- insert or update on table "host_application_trail" violates foreign key constraint "fk_host_application" (23503)
	BEGIN
	
		INSERT INTO host_application_trail (host_application_id, occurred_at, application_event, authorization_event)
		VALUES 
			(5000, CURRENT_TIMESTAMP, 'Submitted', NULL);
		
		RAISE EXCEPTION 'TEST 01 FAILED: record inserted';
			
		EXCEPTION
			WHEN foreign_key_violation THEN 
				RAISE NOTICE 'TEST 01 PASSED: % (%)', SQLERRM, SQLSTATE;
	END;
	
	-- TEST 02
	-- Scenario: Attempt to violate application_event Check
	-- Expected result: Insertion fails
	-- new row for relation "host_application_trail" violates check constraint "ck_application_event" (23514)
	BEGIN
	
		INSERT INTO host_application_trail (host_application_id, occurred_at, application_event, authorization_event)
		VALUES 
			(21, CURRENT_TIMESTAMP, 'NonExisting', NULL);
		
		RAISE EXCEPTION 'TEST 02 FAILED: record inserted';
			
		EXCEPTION
			WHEN check_violation THEN 
				RAISE NOTICE 'TEST 02 PASSED: % (%)', SQLERRM, SQLSTATE;
	END;
	
	-- TEST 03
	-- Scenario: Attempt to violate authorization_event Check
	-- Expected result: Insertion fails
	-- new row for relation "host_application_trail" violates check constraint "ck_authorization_event" (23514)
	BEGIN
	
		INSERT INTO host_application_trail (host_application_id, occurred_at, application_event, authorization_event)
		VALUES 
			(21, CURRENT_TIMESTAMP, NULL, 'nonExisting');
		
		RAISE EXCEPTION 'TEST 03 FAILED: record inserted';
			
		EXCEPTION
			WHEN check_violation THEN 
				RAISE NOTICE 'TEST 03 PASSED: % (%)', SQLERRM, SQLSTATE;
	END;
	
	-- TEST 04
	-- Scenario: Attempt to violate XOR Constraint, Exactly one attribute must be NotNull
	-- Expected result: Insertion fails
	-- new row for relation "host_application_trail" violates check constraint "ck_application_event_xor_authorization_event" (23514)
	BEGIN
	
		INSERT INTO host_application_trail (host_application_id, occurred_at, application_event, authorization_event)
		VALUES 
			(21, CURRENT_TIMESTAMP, 'Submitted', 'Reactivated');
		
		RAISE EXCEPTION 'TEST 04 FAILED: record inserted';
			
		EXCEPTION
			WHEN check_violation THEN 
				RAISE NOTICE 'TEST 04 PASSED: % (%)', SQLERRM, SQLSTATE;
	END;
	
	-- TEST 05
	-- Scenario: Attempt to violate XOR Constraint, Exactly one attribute must be NotNull
	-- Expected result: Insertion fails
	-- new row for relation "host_application_trail" violates check constraint "ck_application_event_xor_authorization_event" (23514)
	BEGIN
	
		INSERT INTO host_application_trail (host_application_id, occurred_at, application_event, authorization_event)
		VALUES 
			(21, CURRENT_TIMESTAMP, NULL, NULL);
		
		RAISE EXCEPTION 'TEST 05 FAILED: record inserted';
			
		EXCEPTION
			WHEN check_violation THEN 
				RAISE NOTICE 'TEST 05 PASSED: % (%)', SQLERRM, SQLSTATE;
	END;

END;
$$;

-- TEST 06 
-- correct insertion
-- Scenario Successful insertion
-- Expected result: New record inserted
BEGIN TRANSACTION;
	INSERT INTO host_application_trail (host_application_id, occurred_at, application_event, authorization_event)
		VALUES 
			(21, CURRENT_TIMESTAMP, NULL, 'Revoked')
	RETURNING *;
ROLLBACK;