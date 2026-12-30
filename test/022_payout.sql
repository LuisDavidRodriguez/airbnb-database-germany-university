-- Validate Relationships
	-- SELECT
	-- 	payout.*,
	-- 	a.app_user_id AS host_id,
	-- 	ba.host_bank_account_id,
	-- 	p.amount,
	-- 	res.check_out,			-- to calculate from here the processed_at and requested_at
	-- 	res.reservation_status
	-- FROM payout
	-- JOIN payment p ON payout.payment_id = p.payment_id
	-- JOIN reservation res ON res.reservation_id = p.reservation_id
	-- JOIN accommodation a ON a.accommodation_id = res.accommodation_id
	-- JOIN host_bank_account ba ON ba.app_user_id = a.app_user_id
	-- WHERE ba.is_primary = TRUE AND ba.is_valid = TRUE;

DO $$
BEGIN

	-- TEST 01
	-- Scenario: Validate both foreign key constraints.
	-- Payouts referencing nonexistent payments
	-- Expected result: insert or update on table "payout" violates foreign key constraint "fk_payment_id" (23503)
	BEGIN
	
		INSERT INTO payout (payment_id,	host_bank_account_id, payout_amount, commission_amount,	payout_status, requested_at)
		VALUES
			(1005,	45, 5, 2.5,	'Pending', CURRENT_TIMESTAMP); -- payment_id 1005 doesn't exist
		
		-- This line shouldn't be reached by the postgree engine.
		RAISE EXCEPTION 'TEST 01 FAILED';
			
		EXCEPTION
			WHEN foreign_key_violation THEN 
				RAISE NOTICE 'TEST 01 PASSED: % (%)', SQLERRM, SQLSTATE;
	END;
	
	-- TEST 02
	-- Scenario: Validate both foreign key constraints.
	-- Payouts referencing nonexistent bank accounts must be rejected.
	-- Expected result: insert or update on table "payout" violates foreign key constraint "fk_host_bank_account_id" (23503)
	BEGIN
	
		INSERT INTO payout (payment_id,	host_bank_account_id, payout_amount, commission_amount,	payout_status, requested_at)
		VALUES
			(1,	1005, 5, 2.5,	'Pending', CURRENT_TIMESTAMP); -- bank_account 1005 doesn't exist
		
		-- This line shouldn't be reached by the postgree engine.
		RAISE EXCEPTION 'TEST 02 FAILED';
			
		EXCEPTION
			WHEN foreign_key_violation THEN 
				RAISE NOTICE 'TEST 02 PASSED: % (%)', SQLERRM, SQLSTATE;
	END;
	
	-- TEST 03
	-- Scenario: Validate that payout_amount is greater than zero.
	-- Zero and negative payout amounts must be rejected.
	-- Expected result: new row for relation "payout" violates check constraint "ck_payout_amount_positive" (23514)
	BEGIN
	
		INSERT INTO payout (payment_id,	host_bank_account_id, payout_amount, commission_amount,	payout_status, requested_at, processed_at)
		VALUES
			(1,	45, -5, 2.5,	'Succeeded', CURRENT_TIMESTAMP, CURRENT_TIMESTAMP + INTERVAL '1 day'); -- (-5) payout_amount should be rejected
		
		-- This line shouldn't be reached by the postgree engine.
		RAISE EXCEPTION 'TEST 03 FAILED';
			
		EXCEPTION
			WHEN check_violation THEN 
				RAISE NOTICE 'TEST 03 PASSED: % (%)', SQLERRM, SQLSTATE;
	END;
	
	-- TEST 04
	-- Scenario: Validate that commission_amount is non-negative.
	-- Negative commission amounts must be rejected.
	-- new row for relation "payout" violates check constraint "ck_commission_valid" (23514)
	BEGIN
	
		INSERT INTO payout (payment_id,	host_bank_account_id, payout_amount, commission_amount,	payout_status, requested_at, processed_at)
		VALUES
			(1,	45, 5, -2.5,	'Succeeded', CURRENT_TIMESTAMP, CURRENT_TIMESTAMP + INTERVAL '1 day'); -- (-2.5) comission_amount should be rejected
		
		-- This line shouldn't be reached by the postgree engine.
		RAISE EXCEPTION 'TEST 04 FAILED';
			
		EXCEPTION
			WHEN check_violation THEN 
				RAISE NOTICE 'TEST 04 PASSED: % (%)', SQLERRM, SQLSTATE;
	END;
	
	-- TEST 05
	-- Scenario: Validate the allowed payout statuses (Pending, Succeeded, Failed).
	-- Invalid payout statuses must be rejected.
	-- new row for relation "payout" violates check constraint "ck_payout_status_in_allowed_values" (23514)
	BEGIN
	
		INSERT INTO payout (payment_id,	host_bank_account_id, payout_amount, commission_amount,	payout_status, requested_at, processed_at)
		VALUES
			(1,	45, 5, 2.5,	'NON_EXIST', CURRENT_TIMESTAMP, CURRENT_TIMESTAMP + INTERVAL '1 day'); -- (-2.5) comission_amount should be rejected
		
		-- This line shouldn't be reached by the postgree engine.
		RAISE EXCEPTION 'TEST 05 FAILED';
			
		EXCEPTION
			WHEN check_violation THEN 
				RAISE NOTICE 'TEST 05 PASSED: % (%)', SQLERRM, SQLSTATE;
	END;
	
	-- TEST 06
	-- Scenario: Validate that processed_at is greater than or equal to requested_at.
	-- A processing timestamp earlier than the request timestamp must be rejected.
	-- new row for relation "payout" violates check constraint "ck_processed_at_valid" (23514)
	BEGIN
	
		INSERT INTO payout (payment_id,	host_bank_account_id, payout_amount, commission_amount,	payout_status, requested_at, processed_at)
		VALUES
			(1,	45, 5, 2.5,	'Succeeded', CURRENT_TIMESTAMP, CURRENT_TIMESTAMP - INTERVAL '1 day'); -- Noticed the sign change in (-) Interval 		
		-- This line shouldn't be reached by the postgree engine.
		RAISE EXCEPTION 'TEST 06 FAILED';
			
		EXCEPTION
			WHEN check_violation THEN 
				RAISE NOTICE 'TEST 06 PASSED: % (%)', SQLERRM, SQLSTATE;
	END;
	
	-- TEST 07
	-- Scenario: Validate the dependency between the payout status and processed_at.
	-- A Pending payout with a non-NULL processed_at must be rejected.
	-- new row for relation "payout" violates check constraint "ck_valid_payout_status_and_processed_at" (23514)
	BEGIN
	
		INSERT INTO payout (payment_id,	host_bank_account_id, payout_amount, commission_amount,	payout_status, requested_at, processed_at)
		VALUES
			(1,	45, 5, 2.5,	'Pending', CURRENT_TIMESTAMP, CURRENT_TIMESTAMP + INTERVAL '1 day'); 		
		-- This line shouldn't be reached by the postgree engine.
		RAISE EXCEPTION 'TEST 07 FAILED';
			
		EXCEPTION
			WHEN check_violation THEN 
				RAISE NOTICE 'TEST 07 PASSED: % (%)', SQLERRM, SQLSTATE;
	END;
	
	-- TEST 08
	-- Scenario: Validate the dependency between the payout status and processed_at.
	-- A Succeeded or Failed payout with a NULL processed_at must be rejected.
	-- new row for relation "payout" violates check constraint "ck_valid_payout_status_and_processed_at" (23514)
	BEGIN
	
		INSERT INTO payout (payment_id,	host_bank_account_id, payout_amount, commission_amount,	payout_status, requested_at, processed_at)
		VALUES
			(1,	45, 5, 2.5,	'Succeeded', CURRENT_TIMESTAMP, NULL); -- Null processed_at	
		-- This line shouldn't be reached by the postgree engine.
		RAISE EXCEPTION 'TEST 08 FAILED';
			
		EXCEPTION
			WHEN check_violation THEN 
				RAISE NOTICE 'TEST 08 PASSED: % (%)', SQLERRM, SQLSTATE;
	END;
END;
$$;

-- TEST 09
-- Scenario: Validate the default timestamp for requested_at.
-- Expected result: If requested_at is omitted, it must default to the current transaction timestamp.
BEGIN TRANSACTION;
	INSERT INTO payout (payment_id,	host_bank_account_id, payout_amount, commission_amount,	payout_status, processed_at)
		VALUES
			(1,	45, 5, 2.5,	'Pending', NULL) -- Omitted requested_at, Null processed_at	
	RETURNING *;

ROLLBACK;

-- TEST 10s
-- Scenario: Successful insertion
-- Expected result: A valid payout must be successfully inserted.
BEGIN TRANSACTION;
	-- Update a reservation_id=1 and add a checked_in_at
	-- (after the addition of the Trigger, I have to update this test to include a checked_in_at)
	UPDATE reservation
	SET checked_in_at = CURRENT_TIMESTAMP - INTERVAL '25 hours' -- Subsracting 25 hours give us the scenario that the guest checked_in 25 hours ago 
	WHERE reservation_id = 1;

	INSERT INTO payout (payment_id,	host_bank_account_id, payout_amount, commission_amount,	payout_status, requested_at, processed_at)
		VALUES
			(1,	45, 5, 2.5,	'Succeeded', current_timestamp , current_timestamp + INTERVAL '1 day');

	SELECT * FROM payout WHERE payment_id = 1;
	
ROLLBACK;

-- DONE!!!!!! I finished with all entities!!!! yeah!!! omg that was difficult!