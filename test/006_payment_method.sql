-- Validate one-to-many relationship
-- SELECT	
-- 	au."name",
-- 	au.email,
-- 	pm.*
-- FROM payment_method pm
-- JOIN app_user au ON pm.app_user_id = au.app_user_id;

DO $$
BEGIN

	-- TEST 01
	-- Scenario: Attempt to register a payment_method with referential intregrity violation
	-- Expected result: Insertion fails
	-- insert or update on table "payment_method" violates foreign key constraint "fk_app_user_id" (23503)
	BEGIN
	
		INSERT INTO payment_method (app_user_id, card_holder_name, last_four_digits, payment_token, card_brand, expiration_month, expiration_year, alias)
		VALUES 
			(5005, 'test_holder_name', '1234', 'payment_token_test', 'Visa', '05', '2027', 'Test_alias');
		
		RAISE EXCEPTION 'TEST 01 FAILED: record inserted';
			
		EXCEPTION
			WHEN foreign_key_violation THEN 
				RAISE NOTICE 'TEST 01 PASSED: % (%)', SQLERRM, SQLSTATE;
	END;
	
	-- TEST 02
	-- Scenario: Attempt to register a payment_method with the same token for the same user.
	-- Expected result: Insertion fails
	-- duplicate key value violates unique constraint "uq_user_id_payment_token" (23505)
	BEGIN
	
		INSERT INTO payment_method (app_user_id, card_holder_name, last_four_digits, payment_token, card_brand, expiration_month, expiration_year, alias)
		VALUES 
			(1, 'test_holder_name', '1234', 'placeholder-payment-Token-1', 'Visa', '05', '2027', 'Test_alias');
		
		RAISE EXCEPTION 'TEST 02 FAILED: record inserted';
			
		EXCEPTION
			WHEN unique_violation THEN 
				RAISE NOTICE 'TEST 02 PASSED: % (%)', SQLERRM, SQLSTATE;
	END;
	
	-- TEST 03
	-- Scenario: expiration_month out of bounds
	-- Expected result: Insertion fails
	-- new row for relation "payment_method" violates check constraint "ck_expiration_month" (23514)
	BEGIN
	
		INSERT INTO payment_method (app_user_id, card_holder_name, last_four_digits, payment_token, card_brand, expiration_month, expiration_year, alias)
		VALUES 
			(1, 'test_holder_name', '1234', 'payment_token_test', 'Visa', '15', '2027', 'Test_alias');
		
		RAISE EXCEPTION 'TEST 03 FAILED: record inserted';
			
		EXCEPTION
			WHEN check_violation THEN 
				RAISE NOTICE 'TEST 03 PASSED: % (%)', SQLERRM, SQLSTATE;
	END;
	
	--	TEST 04
	--	Scenario: Attempt to register an out-of-bounds year
	--	Expected result: Insertion fails
	-- new row for relation "payment_method" violates check constraint "ck_expiration_year" (23514)
	BEGIN
	
		INSERT INTO payment_method (app_user_id, card_holder_name, last_four_digits, payment_token, card_brand, expiration_month, expiration_year, alias)
		VALUES 
			(1, 'test_holder_name', '1234', 'payment_token_test', 'Visa', '12', '100', 'Test_alias');
		
		RAISE EXCEPTION 'TEST 04 FAILED: record inserted';
			
		EXCEPTION
			WHEN check_violation THEN 
				RAISE NOTICE 'TEST 04 PASSED: % (%)', SQLERRM, SQLSTATE;
	END;
	
	--	TEST 05
	--	Scenario: Attempt to register an out-of-bounds last_four_digits
	--	Expected result: Insertion fails
	-- new row for relation "payment_method" violates check constraint "ck_last_four_digits" (23514)
	BEGIN
	
		INSERT INTO payment_method (app_user_id, card_holder_name, last_four_digits, payment_token, card_brand, expiration_month, expiration_year, alias)
		VALUES 
			(1, 'test_holder_name', '1B3A', 'payment_token_test', 'Visa', '12', '2032', 'Test_alias');
		
		RAISE EXCEPTION 'TEST 05 FAILED: record inserted';
			
		EXCEPTION
			WHEN check_violation THEN 
				RAISE NOTICE 'TEST 05 PASSED: % (%)', SQLERRM, SQLSTATE;
	END;
	

END;
$$;

-- TEST 06 
-- Payment correct payment method should be inserted
-- Scenario Successful insertion
-- Expected result: New record inserted
BEGIN TRANSACTION;
	INSERT INTO payment_method (app_user_id, card_holder_name, last_four_digits, payment_token, card_brand, expiration_month, expiration_year, alias)
		VALUES 
			(1, 'test_holder_name', '1234', 'payment_token_test', 'Visa', '12', '2032', 'Test_alias')
	RETURNING *;
ROLLBACK;