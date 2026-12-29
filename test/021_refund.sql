-- Validaterelationships with FK keys
-- SELECT
-- 	refund.*,
-- 	r.guest_id,
-- 	r.check_in,
-- 	r.check_out,
-- 	r.accommodation_id,
-- 	r.reservation_status,
-- 	p.payment_status,
-- 	p.amount AS total_amount
-- FROM refund
-- JOIN payment p ON refund.payment_id  = p.payment_id
-- JOIN reservation r ON p.reservation_id = r.reservation_id;

DO $$
BEGIN

	-- TEST 01
	-- Scenario:  Validate the foreign key constraint.
	-- Expected result: Insertion fails
	-- Refunds referencing nonexistent payments must be rejected.
	-- insert or update on table "refund" violates foreign key constraint "payment_id" (23503)
	BEGIN
	
		INSERT INTO refund (payment_id,	amount,	requested_at, processed_at,	status)
		VALUES 
			(1050,	150,	CURRENT_TIMESTAMP, CURRENT_TIMESTAMP + INTERVAL '45 minutes',	'Failed');
		
		RAISE EXCEPTION 'TEST 01 FAILED';
			
		EXCEPTION
			WHEN foreign_key_violation THEN 
				RAISE NOTICE 'TEST 01 PASSED: % (%)', SQLERRM, SQLSTATE;
	END;
	
	-- TEST 02
	-- Scenario:  Validate that the refund amount is greater than zero.
	-- Expected result: Insertion fails
	-- Zero and negative refund amounts must be rejected.
	-- new row for relation "refund" violates check constraint "ck_amount_positive" (23514)
	BEGIN
	
		INSERT INTO refund (payment_id,	amount,	requested_at, processed_at,	status)
		VALUES 
			(1,	-150,	CURRENT_TIMESTAMP, CURRENT_TIMESTAMP + INTERVAL '45 minutes',	'Failed');
		
		RAISE EXCEPTION 'TEST 02 FAILED';
			
		EXCEPTION
			WHEN check_violation THEN 
				RAISE NOTICE 'TEST 02 PASSED: % (%)', SQLERRM, SQLSTATE;
	END;
	
	-- TEST 03
	-- Scenario: Validate the allowed refund statuses (Pending, Processed, Failed).
	-- Expected result: Insertion fails
	-- Invalid refund statuses must be rejected.
	-- new row for relation "refund" violates check constraint "ck_status_in_allowed_values" (23514)
	BEGIN
	
		INSERT INTO refund (payment_id,	amount,	requested_at, processed_at,	status)
		VALUES 
			(1,	150,	CURRENT_TIMESTAMP, CURRENT_TIMESTAMP + INTERVAL '45 minutes',	'NON_EXIST');
		
		RAISE EXCEPTION 'TEST 03 FAILED';
			
		EXCEPTION
			WHEN check_violation THEN 
				RAISE NOTICE 'TEST 03 PASSED: % (%)', SQLERRM, SQLSTATE;
	END;
	
	-- TEST 04
	-- Scenario: Validate that processed_at is greater than or equal to requested_at.
	-- Expected result: Insertion fails
	-- A processing timestamp earlier than the request timestamp must be rejected.
	-- new row for relation "refund" violates check constraint "ck_valid_processed_at" (23514)
	BEGIN
	
		INSERT INTO refund (payment_id,	amount,	requested_at, processed_at,	status)
		VALUES 
			(1,	150,	CURRENT_TIMESTAMP, CURRENT_TIMESTAMP - INTERVAL '45 minutes',	'Failed'); -- I changed the sign in (- INTERVAL) that shuld violate the check
		
		RAISE EXCEPTION 'TEST 04 FAILED';
			
		EXCEPTION
			WHEN check_violation THEN 
				RAISE NOTICE 'TEST 04 PASSED: % (%)', SQLERRM, SQLSTATE;
	END;
	
	-- TEST 05
	-- Scenario: Validate the dependency between the refund status and processed_at.
	-- Expected result: Insertion fails
	-- A Pending refund with a non-NULL processed_at must be rejected. Pending hasen't been processed yet therefore processed_at must be NULL
	-- new row for relation "refund" violates check constraint "ck_valid_status_and_processed_at" (23514)
	BEGIN
	
		INSERT INTO refund (payment_id,	amount,	requested_at, processed_at,	status)
		VALUES 
			(1,	150,	CURRENT_TIMESTAMP, CURRENT_TIMESTAMP + INTERVAL '45 minutes',	'Pending');
		
		RAISE EXCEPTION 'TEST 05 FAILED';
			
		EXCEPTION
			WHEN check_violation THEN 
				RAISE NOTICE 'TEST 05 PASSED: % (%)', SQLERRM, SQLSTATE;
	END;
	
	-- TEST 06
	-- Scenario: Validate the dependency between the refund status and processed_at.
	-- Expected result: Insertion fails
	-- A Processed or Failed refund with a NULL processed_at must be rejected.
	-- new row for relation "refund" violates check constraint "ck_valid_status_and_processed_at" (23514)
	BEGIN
	
		INSERT INTO refund (payment_id,	amount,	requested_at, processed_at,	status)
		VALUES 
			(1,	150,	CURRENT_TIMESTAMP, NULL,	'Processed');
		
		RAISE EXCEPTION 'TEST 06 FAILED';
			
		EXCEPTION
			WHEN check_violation THEN 
				RAISE NOTICE 'TEST 06 PASSED: % (%)', SQLERRM, SQLSTATE;
	END;


END;
$$;

ROLLBACK;

-- TEST 07
-- correct insertion
-- Validate the default timestamp for requested_at.
--If requested_at is omitted, it must default to the current transaction timestamp.
-- Expected result: New record inserted
BEGIN TRANSACTION;
	INSERT INTO refund (payment_id,	amount,	processed_at,	status)
		VALUES 
			(1,	150, CURRENT_TIMESTAMP + INTERVAL '45 minutes',	'Processed') -- Requested at omitted
	RETURNING *;
ROLLBACK;

-- TEST 08
-- correct insertion
-- Validate that multiple refunds can reference the same payment.
-- If requested_at is omitted, it must default to the current transaction timestamp.
-- Expected result: New record inserted
BEGIN TRANSACTION;
	INSERT INTO refund (payment_id,	amount,	processed_at,	status)
		VALUES 
			(1,	70, CURRENT_TIMESTAMP + INTERVAL '45 minutes',	'Failed'), -- Requested at omitted
			(1,	10, CURRENT_TIMESTAMP + INTERVAL '55 minutes',	'Processed'), -- Requested at omitted
			(1,	15, CURRENT_TIMESTAMP + INTERVAL '60 minutes',	'Processed') -- Requested at omitted
	RETURNING *;

	SELECT * FROM refund WHERE payment_id = 1;
ROLLBACK;
