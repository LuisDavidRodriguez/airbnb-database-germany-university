-- Validaterelationships with FK keys
-- SELECT
-- 	r.guest_id,
-- 	p.*,
-- 	au.name,
-- 	au.email
-- FROM payment p
-- JOIN reservation r ON r.reservation_id = p.reservation_id 
-- JOIN app_user au ON au.app_user_id  = r.guest_id;

DO $$
BEGIN

	-- TEST 01
	-- Scenario: Validate both foreign key constraints.
	-- Expected result: Insertion fails
	-- Payments referencing nonexistent reservations or payment methods must be rejected.
	--  insert or update on table "payment" violates foreign key constraint "fk_payment_method_id" (23503)
	BEGIN
	
		INSERT INTO payment (payment_method_id,	payment_status,	reservation_id,	amount,	currency, attempted_at,	failure_code)
		VALUES
			(1005, 'Failed', 1,	500,'EUR', CURRENT_TIMESTAMP ,	'TIMEOUT'); --Payment method id 1005 does not exist
		
		RAISE EXCEPTION 'TEST 01 FAILED';
			
		EXCEPTION
			WHEN foreign_key_violation THEN 
				RAISE NOTICE 'TEST 01 PASSED: % (%)', SQLERRM, SQLSTATE;
	END;	
	
	-- TEST 02
	-- Scenario: Validate both foreign key constraints.
	-- Expected result: Insertion fails
	-- Payments referencing nonexistent reservations or payment methods must be rejected.
	-- insert or update on table "payment" violates foreign key constraint "fk_reservation_id" (23503)
	BEGIN
	
		INSERT INTO payment (payment_method_id,	payment_status,	reservation_id,	amount,	currency, attempted_at,	failure_code)
		VALUES
			(1, 'Failed', 1005,	500,'EUR', CURRENT_TIMESTAMP ,	'TIMEOUT'); -- Reservation id 1005 does not exist
		
		RAISE EXCEPTION 'TEST 02 FAILED';
			
		EXCEPTION
			WHEN foreign_key_violation THEN 
				RAISE NOTICE 'TEST 02 PASSED: % (%)', SQLERRM, SQLSTATE;
	END;
	
	-- TEST 03
	-- Scenario: Validate that the payment amount is greater than zero.
	-- Expected result: Insertion fails
	-- Zero and negative payment amounts must be rejected.
	-- new row for relation "payment" violates check constraint "ck_amount_positive" (23514)
	BEGIN
	
		INSERT INTO payment (payment_method_id,	payment_status,	reservation_id,	amount,	currency, attempted_at,	failure_code)
		VALUES
			(1, 'Failed', 1, -500,'EUR', CURRENT_TIMESTAMP ,	'TIMEOUT');
		
		RAISE EXCEPTION 'TEST 03 FAILED';
			
		EXCEPTION
			WHEN check_violation THEN 
				RAISE NOTICE 'TEST 03 PASSED: % (%)', SQLERRM, SQLSTATE;
	END;
	
	-- TEST 04
	-- Scenario: Validate the allowed payment statuses (Pending, Succeeded, Failed).
	-- Expected result: Insertion fails
	-- Invalid payment statuses must be rejected.
	-- new row for relation "payment" violates check constraint "ck_payment_status_in_allowed_values" (23514)
	BEGIN
	
		INSERT INTO payment (payment_method_id,	payment_status,	reservation_id,	amount,	currency, attempted_at,	failure_code)
		VALUES
			(1, 'NON_EXIST', 1, 500,'EUR', CURRENT_TIMESTAMP ,	'TIMEOUT');
		
		RAISE EXCEPTION 'TEST 04 FAILED';
			
		EXCEPTION
			WHEN check_violation THEN 
				RAISE NOTICE 'TEST 04 PASSED: % (%)', SQLERRM, SQLSTATE;
	END;

END;
$$;

ROLLBACK;

-- TEST 05
-- correct insertion
-- Validate the default timestamp for attempted_at.
-- If attempted_at is omitted, it must default to the current transaction timestamp.
-- Expected result: New record inserted
BEGIN TRANSACTION;
	INSERT INTO payment (payment_method_id,	payment_status,	reservation_id,	amount,	currency, failure_code)
		VALUES
			(1, 'Failed', 1, 500,'EUR', 'TIMEOUT') -- attempted_at not provided
	RETURNING *;
ROLLBACK;

-- TEST 06
-- correct insertion
-- Validate that multiple payment attempts can reference the same reservation.
-- Multiple payment attempts for the same reservation must be accepted.
-- Expected result: New record inserted
BEGIN TRANSACTION;
	INSERT INTO payment (payment_method_id,	payment_status,	reservation_id,	amount,	currency, failure_code)
		VALUES
			(1, 'Failed', 1, 500,'EUR', 'TIMEOUT'),
			(1, 'Pending', 1, 150,'EUR', ''),
			(1, 'Succeeded', 1, 10,'EUR', '')
	RETURNING *;

	SELECT * FROM payment WHERE reservation_id = 1;
ROLLBACK;