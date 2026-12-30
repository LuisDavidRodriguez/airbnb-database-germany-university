-- Validate one-to-many relationship
-- SELECT	
-- 	au."name",
-- 	au.email,
-- 	ha.*
-- FROM host_application ha
-- JOIN app_user au ON ha.app_user_id = au.app_user_id;

DO $$
BEGIN

	-- TEST 01
	-- Scenario: Attempt to register a payment_method with nonexistent app_user_id
	-- Expected result: Insertion fails
	-- insert or update on table "host_application" violates foreign key constraint "fk_app_user" (23503)
	BEGIN
	
		INSERT INTO host_application (app_user_id, application_date)
		VALUES 
			(5005, '2026-12-12');
		
		RAISE EXCEPTION 'TEST 01 FAILED: record inserted';
			
		EXCEPTION
			WHEN foreign_key_violation THEN 
				RAISE NOTICE 'TEST 01 PASSED: % (%)', SQLERRM, SQLSTATE;
	END;

END;
$$;

-- TEST 02 
-- Payment correct payment method should be inserted
-- Scenario Successful insertion
-- Expected result: New record inserted
BEGIN TRANSACTION;
	INSERT INTO host_application (app_user_id, application_date)
		VALUES 
			(1, '2026-12-12')
	RETURNING *;
ROLLBACK;