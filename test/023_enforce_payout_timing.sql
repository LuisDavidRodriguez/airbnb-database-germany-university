DO $$
BEGIN
	-- TEST 01
	-- Scenario: Validate our trigger trg_validate_payout_timing
	-- A Succeeded insertion should fail if the elapsing time is less than 24hr
	-- Expected result:
	-- Payout rejected: fewer than 24 hours have elapsed. (23514) our defined error  message in our trigger
	BEGIN
		-- Update a reservation_id=1 and add a checked_in_at as CURRENT_TIMESTAMP
		UPDATE reservation
		SET checked_in_at = CURRENT_TIMESTAMP - INTERVAL '10 hours' -- Subsracting 10 hours give us the scenario that the guest checked_in 10 hours ago 
		WHERE reservation_id = 1;
		
		--SELECT * FROM reservation WHERE reservation_id = 1
		--SELECT * FROM payment WHERE reservation_id = 1
	
		-- The PaymentID = 1 belogs to reservation_id 1
		-- This insertion should trigger the trigger xD internaly it will get the payment -> reservation -> checked_in_at
		-- And reject the insertion because the elapsed time (10 hours) is not over 24
		INSERT INTO payout (payment_id,	host_bank_account_id, payout_amount, commission_amount,	payout_status, requested_at, processed_at)
		VALUES
			(1,	45, 50, 2.5,	'Succeeded', current_timestamp , current_timestamp);
		-- This line shouldn't be reached by the postgree engine.
		RAISE EXCEPTION 'TEST 01 FAILED';
			
		EXCEPTION
			WHEN check_violation THEN 
				RAISE NOTICE 'TEST 01 PASSED: % (%)', SQLERRM, SQLSTATE;
	END;
	
	-- TEST 02
	-- Scenario: Validate our trigger trg_validate_payout_timing
	-- A Succeeded insertion should fail if the checked_in_at is NULL
	-- Expected result:
	-- No valid guest arrival found. (23514)
	BEGIN
		-- Update a reservation_id=1 and add a checked_in_at as CURRENT_TIMESTAMP
		UPDATE reservation
		SET checked_in_at = NULL -- guest hasn't checked_in
		WHERE reservation_id = 1;
	
		-- The PaymentID = 1 belogs to reservation_id 1
		-- This insertion should trigger the trigger xD internaly it will get the payment -> reservation -> checked_in_at
		-- And reject the insertion because the the checked_in_at is NULL
		INSERT INTO payout (payment_id,	host_bank_account_id, payout_amount, commission_amount,	payout_status, requested_at, processed_at)
		VALUES
			(1,	45, 50, 2.5,	'Succeeded', current_timestamp , current_timestamp);
		-- This line shouldn't be reached by the postgree engine.
		RAISE EXCEPTION 'TEST 02 FAILED';
			
		EXCEPTION
			WHEN check_violation THEN 
				RAISE NOTICE 'TEST 02 PASSED: % (%)', SQLERRM, SQLSTATE;
	END;
	
	-- TEST 03
	-- Scenario: Validate our trigger trg_validate_payout_timing
	-- A premature UPDATE payout from Pending to Succeeded state should fail
	-- Expected result:
	-- Payout rejected: fewer than 24 hours have elapsed. (23514)
	DECLARE
		inserted_pending_payout_id BIGINT;
	BEGIN
		
		-- Update a reservation_id=1 and add a checked_in_at as CURRENT_TIMESTAMP
		UPDATE reservation
		SET checked_in_at = CURRENT_TIMESTAMP - INTERVAL '15 hours' -- Subsracting 15 hours give us the scenario that the guest checked_in 15 hours ago
		WHERE reservation_id = 1;
	
		-- The PaymentID = 1 belogs to reservation_id 1
		-- Insert a pending payout should be allowed even if the elapsed time is less than 24 hours
		INSERT INTO payout (payment_id,	host_bank_account_id, payout_amount, commission_amount,	payout_status, requested_at)
		VALUES
			(1,	45, 50, 2.5,	'Pending', current_timestamp)
		RETURNING payout_id INTO inserted_pending_payout_id;
		
		-- Attempt to UPDATE
		-- This Update should trigger the trigger xD internaly it will get the payment -> reservation -> checked_in_at
		-- And reject the Update because the elapsed time (15 hours) is not over 24
		UPDATE payout
		SET
			payout_status = 'Succeeded',
			processed_at = CURRENT_TIMESTAMP
		WHERE payout_id = inserted_pending_payout_id;
		
		-- This line shouldn't be reached by the postgree engine.
		RAISE EXCEPTION 'TEST 03 FAILED';
			
		EXCEPTION
			WHEN check_violation THEN 
				RAISE NOTICE 'TEST 03 PASSED: % (%)', SQLERRM, SQLSTATE;
	END;
END;
$$;

-- TEST 04
-- Scenario: Validate our trigger trg_validate_payout_timing
-- A Succeeded insertion should SUCCEED if the elapsing time is exactly 24hr
-- Expected result:
-- Payout Insertion succeeded: exactly 24 hours have elapsed.
BEGIN TRANSACTION;
		-- Update a reservation_id=1 and add a checked_in_at as CURRENT_TIMESTAMP
		UPDATE reservation
		SET checked_in_at = CURRENT_TIMESTAMP - INTERVAL '24 hours' -- Subsracting 24 hours give us the scenario that the guest checked_in 24 hours ago 
		WHERE reservation_id = 1;
	
		-- The PaymentID = 1 belogs to reservation_id 1
		-- This insertion should trigger the trigger xD internaly it will get the payment -> reservation -> checked_in_at
		-- And accept the insertion because the elapsed time (24 hours) is exactly 24 hours
		INSERT INTO payout (payment_id,	host_bank_account_id, payout_amount, commission_amount,	payout_status, requested_at, processed_at)
		VALUES
			(1,	45, 50, 2.5,	'Succeeded', current_timestamp , current_timestamp)
		RETURNING *;
ROLLBACK;

-- TEST 05
-- Scenario: Validate our trigger trg_validate_payout_timing
-- A Succeeded insertion should SUCCEED if the elapsing time is more than 24hr
-- Expected result:
-- Payout Insertion succeeded: more than 25 hours have elapsed.
BEGIN TRANSACTION;
		-- Update a reservation_id=1 and add a checked_in_at
		UPDATE reservation
		SET checked_in_at = CURRENT_TIMESTAMP - INTERVAL '25 hours' -- Subsracting 25 hours give us the scenario that the guest checked_in 25 hours ago 
		WHERE reservation_id = 1;
	
		-- The PaymentID = 1 belogs to reservation_id 1
		-- This insertion should trigger the trigger xD internaly it will get the payment -> reservation -> checked_in_at
		-- And accept the insertion because the elapsed time (25 hours) is more than 24 hours
		INSERT INTO payout (payment_id,	host_bank_account_id, payout_amount, commission_amount,	payout_status, requested_at, processed_at)
		VALUES
			(1,	45, 50, 2.5,	'Succeeded', current_timestamp , current_timestamp)
		RETURNING *;
ROLLBACK;

-- TEST 06
-- Scenario: Validate our trigger trg_validate_payout_timing
-- Insertion should SUCCEED if the Payout status is different than Succeeded and the guest hasn't checked_in yet
-- Expected result:
-- Payout Insertion succeeded: Pending status
BEGIN TRANSACTION;
		-- Update a reservation_id=1 and add a checked_in_at
		UPDATE reservation
		SET checked_in_at = NULL -- guest hasn't checked_in
		WHERE reservation_id = 1;
	
		-- The PaymentID = 1 belongs to reservation_id 1
		-- This insertion should trigger the trigger xD internaly it will get the payment -> reservation -> checked_in_at
		-- And accept the insertion because Pending status is allowed even if checked_in_at is NULL
		INSERT INTO payout (payment_id,	host_bank_account_id, payout_amount, commission_amount,	payout_status, requested_at)
		VALUES
			(1,	45, 50, 2.5, 'Pending', current_timestamp)
		RETURNING *;
ROLLBACK;