DO $$
BEGIN

	-- TEST 01
	-- Validate our trigger trg_validate_refunds_amount
	-- Scenario: Refund exceeds availibable refundable amount with previous refunds!
	-- Expected result:
	-- Refund rejected
	-- Refund amount is greater than the available refundable amount (23514)
	BEGIN
	
		-- SELECT * FROM payment;
		-- SELECT * FROM refund WHERE payment_id = 29;
		-- The PaymentID = 29 has an amount of 918.5 and 5 previously Processed refunds by 167 each = 835
		-- For this insertion the available refundable amount is 918.5 - 835 = 83,5
		-- Hence 85EUR should be rejected.
		INSERT INTO refund (payment_id,	amount,	processed_at,	status)
		VALUES 
			(29,	85, CURRENT_TIMESTAMP + INTERVAL '45 minutes',	'Processed');

		-- This line shouldn't be reached by the postgree engine.
		RAISE EXCEPTION 'TEST 01 FAILED';
			
		EXCEPTION
			WHEN check_violation THEN 
				RAISE NOTICE 'TEST 01 PASSED: % (%)', SQLERRM, SQLSTATE;
	END;
	
	-- TEST 02
	-- Validate our trigger trg_validate_refunds_amount
	-- Scenario: Single refund exceeds payment amount, without previous refunds
	-- Expected result:
	-- Refund rejected
	-- Refund amount is greater than the available refundable amount (23514)
	BEGIN
	
		--		SELECT *
		--		FROM payment p 
		--		WHERE payment_status = 'Succeeded'
		--		AND NOT EXISTS (
		--			SELECT payment_id
		--			FROM refund r
		--			WHERE r.payment_id = p.payment_id
		--		);
		-- SELECT * FROM refund WHERE payment_id = 14;
		-- The PaymentID = 14 has a payment amount of 555.5 no previous refunds!
		-- For this insertion the available refundable amount is 555.5
		-- Hence 560EUR should be rejected.
		INSERT INTO refund (payment_id,	amount,	processed_at,	status)
		VALUES 
			(20,	560, CURRENT_TIMESTAMP + INTERVAL '45 minutes',	'Processed');

		-- This line shouldn't be reached by the postgree engine.
		RAISE EXCEPTION 'TEST 02 FAILED';
			
		EXCEPTION
			WHEN check_violation THEN 
				RAISE NOTICE 'TEST 02 PASSED: % (%)', SQLERRM, SQLSTATE;
	END;
	
	-- TEST 03
	-- Validate our trigger trg_validate_refunds_amount
	-- Scenario: Refund references an unsuccessful payment.
	-- Expected result:
	-- Refund rejected
	-- No successful payment found. (23514)
	BEGIN
	
		-- SELECT * FROM payment WHERE payment_status = 'Failed'	
		-- The PaymentID = 43 has a payment amount of 632.5 and has a Failed status
		-- This insertion should be caught by our early return not even calculating the refundable amount
		INSERT INTO refund (payment_id,	amount,	processed_at,	status)
		VALUES 
			(43,	560, CURRENT_TIMESTAMP + INTERVAL '45 minutes',	'Processed');

		-- This line shouldn't be reached by the postgree engine.
		RAISE EXCEPTION 'TEST 03 FAILED';
			
		EXCEPTION
			WHEN check_violation THEN 
				RAISE NOTICE 'TEST 03 PASSED: % (%)', SQLERRM, SQLSTATE;
	END;
	
	-- TEST 04
	-- Validate our trigger trg_validate_refunds_amount
	-- Scenario: Excessive refund UPDATE.
	-- Expected result:
	-- UPDATE Refund rejected
	-- Refund amount is greater than the available refundable amount (23514)
	-- paymentId: 29 ,payment_amount: 918.50, available_amount_to_be_refunded: 250.50
	BEGIN
	
		-- SELECT * FROM payment;
		-- SELECT * FROM refund WHERE payment_id = 29;
		-- The PaymentID = 29 has an amount of 918.5 and 5 previously Processed refunds by 167 each = 835
		-- we will use the refund_id = 11 to be updated from 167 to 255
		-- This UPDATE should test our TG_OP and OLD.refund_id logic
		-- Therefore the original amount of 167 should be excluded from our aggregation
		-- instead of taking into account 5 records of 167 each would take only 4, 4* 167 = 668
		-- For this UPDATE the available refundable amount is 918.5 - 668 = 250,5
		-- Hence 255 EUR should be rejected.
		-- NOTICE how the refundable amount increased from 83,5 in TEST 01 insertion versus 250,5 in this UPDATE this because OLD.refund_id is correctly excluded from the aggregation.
		UPDATE refund
		SET amount = 255
		WHERE refund_id = 11;

		-- This line shouldn't be reached by the postgree engine.
		RAISE EXCEPTION 'TEST 04 FAILED';
			
		EXCEPTION
			WHEN check_violation THEN 
				RAISE NOTICE 'TEST 04 PASSED: % (%)', SQLERRM, SQLSTATE;
	END;
	
	-- TEST 05
	-- Validate our trigger trg_validate_refunds_amount
	-- Scenario: Insert a Failed refund, then update its status to Processed.
	-- Expected result:
	-- If the refund amount is greater than the refundagle amount the UPDATE status should be rejected,
	-- paymentId: 29 ,payment_amount: 918.50, available_amount_to_be_refunded: 83.50 
	-- Refund amount is greater than the available refundable amount (23514)
	DECLARE
		inserted_failed_refund_id BIGINT;
	BEGIN
	
		-- SELECT * FROM payment;
		-- SELECT * FROM refund WHERE payment_id = 29;
		-- The PaymentID = 29 has an amount of 918.5 and 5 previously Processed refunds by 167 each = 835
		-- For this UPDATE the available refundable amount is 918.5 - 835 = 83,5
		-- We will insert a Failed refund for 100, this insertion should be accepted,
		-- afterwards we will update the status to 'Processed' here the UPDATE should be rejected
		INSERT INTO refund (payment_id,	amount,	processed_at,	status)
		VALUES 
			(29,	100, CURRENT_TIMESTAMP + INTERVAL '45 minutes',	'Failed')
		RETURNING refund_id INTO inserted_failed_refund_id;
			
		UPDATE refund
		SET 
			status = 'Processed'
		WHERE refund_id = inserted_failed_refund_id;

		-- This line shouldn't be reached by the postgree engine.
		RAISE EXCEPTION 'TEST 05 FAILED';
			
		EXCEPTION
			WHEN check_violation THEN 
				RAISE NOTICE 'TEST 05 PASSED: % (%)', SQLERRM, SQLSTATE;
	END;	

END;
$$;

-- TEST 06
-- Validate our trigger trg_validate_refunds_amount
-- Scenario: Insert exactly the refundable amount to test boundary condition
-- Expected result: insertion succeeds 
BEGIN TRANSACTION;

	-- SELECT * FROM payment;
	-- SELECT * FROM refund WHERE payment_id = 29;
	-- The PaymentID = 29 has an amount of 918.5 and 5 previously Processed refunds by 167 each = 835
	-- For this insertion the available refundable amount is 918.5 - 835 = 83,5
	INSERT INTO refund (payment_id,	amount,	processed_at,	status)
	VALUES 
		(29, 83.5, CURRENT_TIMESTAMP + INTERVAL '45 minutes',	'Processed')
	RETURNING *;

ROLLBACK;

-- TEST 07
-- Validate our trigger trg_validate_refunds_amount
-- Scenario: a Failed refund even if it is greater than the refundable amount limit 
-- Expected result: insertion succeeds 
BEGIN TRANSACTION;

	-- SELECT * FROM payment;
	-- SELECT * FROM refund WHERE payment_id = 29;
	-- The PaymentID = 29 has an amount of 918.5 and 5 previously Processed refunds by 167 each = 835
	-- For this UPDATE the available refundable amount is 918.5 - 835 = 83,5
	-- We will insert a Failed refund for 500, this insertion should be accepted,
	-- afterwards we will update the status to 'Processed' here the UPDATE should be rejected
	INSERT INTO refund (payment_id,	amount,	processed_at,	status)
	VALUES 
		(29, 500, CURRENT_TIMESTAMP + INTERVAL '45 minutes',	'Failed')
	RETURNING *;

ROLLBACK;

-- TEST 08
-- Validate our trigger trg_validate_refunds_amount
-- Scenario: An updated should be allowed avoiding double counting
-- Expected result: insertion succeeds 
-- output confirms that OLD.refund_id is correctly excluded from the aggregation.
BEGIN TRANSACTION;

	-- SELECT * FROM payment;
	-- SELECT * FROM refund WHERE payment_id = 29;
	-- The PaymentID = 29 has an amount of 918.5 and 5 previously Processed refunds by 167 each = 835
	-- we will use the refund_id = 11 to be updated from 167 to 245
	-- This UPDATE should test our TG_OP and OLD.refund_id logic
	-- Therefore the original amount of 167 should be excluded from our aggregation
	-- instead of taking into account 5 records of 167 each, it would take only 4, 4* 167 = 668
	-- For this UPDATE the available refundable amount is 918.5 - 668 = 250,5
	-- Hence 245 EUR should be inserted.
	-- NOTICE how the refundable amount increased from 83,5 in TEST 01 insertion versus 250,5 in this UPDATE this because OLD.refund_id is correctly excluded from the aggregation.
		
	UPDATE refund
	SET amount = 245
	WHERE refund_id = 11
	RETURNING *;

ROLLBACK;

-- TEST 09
-- CONCURRENCY TEST see the Slide to know how to run it.
-- We'll simulate two simultaneous refund requests of €50 against payment ID 29, which has €83.50 available.
-- Individually, both requests are valid. Together, they exceed the available balance.
-- This will demonstrate whether the pessimistic locking strategy actually prevents a race condition!
BEGIN TRANSACTION;

	-- SELECT * FROM payment;
	-- SELECT * FROM refund WHERE payment_id = 29;
	-- The PaymentID = 29 has an amount of 918.5 and 5 previously Processed refunds by 167 each = 835
	-- For this insertion the available refundable amount is 918.5 - 835 = 83,5
	-- We will insert one records for 50 EUR
	-- IN ANOTHER INSTANSE OF DBEAVER WE HAVE TO RUN THIS SAME TEST
		
	INSERT INTO refund (payment_id,	amount,	processed_at,	status)
	VALUES 
		(29,	50, CURRENT_TIMESTAMP + INTERVAL '45 minutes',	'Processed')
	RETURNING *;
-- COMMIT; 
--ROLLBACK -- DO NOT RUN ROLLBACK OR COMMIT, CHECK SESSION TWO, SESSION TWO SHOULD WAIT TILL SESSION ONE COMMITS

--After successfuly validation please delete the record
-- DELETE FROM refund
-- WHERE payment_id = 29 AND amount = 50;