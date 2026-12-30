-- Validate one-to-many relationship
-- SELECT
-- 	a.name,
-- 	r.*,
-- 	au."name",
-- 	au.email
-- FROM reservation r
-- JOIN app_user au ON au.app_user_id  = r.guest_id 
-- JOIN accommodation a ON a.accommodation_id  = r.accommodation_id;

DO $$
BEGIN

	-- TEST 01
	-- Scenario: Validate foreign key integrity. Nonexistent accommodation IDs must be rejected.
	-- Expected result: Insertion fails
	-- insert or update on table "reservation" violates foreign key constraint "fk_accommodation_id" (23503)
	BEGIN
	
		INSERT INTO reservation(guest_id, accommodation_id,	check_in, check_out, total,	detailed_price_items, reservation_status)
		VALUES 
			(1, 1005, '2026-12-19', '2026-12-25', 500,	'{}', 'Confirmed');
		
		RAISE EXCEPTION 'TEST 01 FAILED';
			
		EXCEPTION
			WHEN foreign_key_violation THEN 
				RAISE NOTICE 'TEST 01 PASSED: % (%)', SQLERRM, SQLSTATE;
	END;
	
	-- TEST 02
	-- Scenario: Validate foreign key integrity. Nonexistent user IDs must be rejected.
	-- Expected result: Insertion fails
	-- insert or update on table "reservation" violates foreign key constraint "fk_guest_id" (23503)
	BEGIN
	
		INSERT INTO reservation(guest_id, accommodation_id,	check_in, check_out, total,	detailed_price_items, reservation_status)
		VALUES 
			(1005, 6, '2027-12-19', '2027-12-25', 500,	'{}', 'Confirmed');
		
		RAISE EXCEPTION 'TEST 02 FAILED';
			
		EXCEPTION
			WHEN foreign_key_violation THEN 
				RAISE NOTICE 'TEST 02 PASSED: % (%)', SQLERRM, SQLSTATE;
	END;
	
	-- TEST 03
	-- Scenario: Validate that the total price is non-negative.
	-- Expected result: Negative total prices must be rejected.
	-- new row for relation "reservation" violates check constraint "ck_total_greater_than_0" (23514)
	BEGIN
	
		INSERT INTO reservation(guest_id, accommodation_id,	check_in, check_out, total,	detailed_price_items, reservation_status)
		VALUES 
			(1, 6, '2027-12-19', '2027-12-25', -500,	'{}', 'Confirmed');
		
		RAISE EXCEPTION 'TEST 03 FAILED';
			
		EXCEPTION
			WHEN check_violation THEN 
				RAISE NOTICE 'TEST 03 PASSED: % (%)', SQLERRM, SQLSTATE;
	END;
	
	-- TEST 04
	-- Scenario: Validate the allowed reservation statuses.
	-- Expected result: Invalid reservation statuses must be rejected.
	-- new row for relation "reservation" violates check constraint "ck_reservation_in_allowed_values" (23514)
	BEGIN
	
		INSERT INTO reservation(guest_id, accommodation_id,	check_in, check_out, total,	detailed_price_items, reservation_status)
		VALUES 
			(1, 6, '2027-12-19', '2027-12-25', 500,	'{}', 'NON_EXISTENT');
		
		RAISE EXCEPTION 'TEST 04 FAILED';
			
		EXCEPTION
			WHEN check_violation THEN 
				RAISE NOTICE 'TEST 04 PASSED: % (%)', SQLERRM, SQLSTATE;
	END;
	
	-- TEST 05
	-- Scenario: Validate that the check-out date is greater than the check-in date.
	-- Expected result: A check-out date equal to or earlier than the check-in date must be rejected.
	-- new row for relation "reservation" violates check constraint "ck_check_out_greater_than_check_in" (23514)
	BEGIN
	
		INSERT INTO reservation(guest_id, accommodation_id,	check_in, check_out, total,	detailed_price_items, reservation_status)
		VALUES 
			(1, 6, '2027-12-19', '2027-11-25', 500,	'{}', 'Confirmed');
		
		RAISE EXCEPTION 'TEST 05 FAILED';
			
		EXCEPTION
			WHEN check_violation THEN 
				RAISE NOTICE 'TEST 05 PASSED: % (%)', SQLERRM, SQLSTATE;
	END;
	
	-- TEST 06
	-- Scenario: Validate the GiST exclusion constraint preventing overlapping active reservations for the same accommodation
	-- Accommodation id 2 has already one reservation 2026-12-18 as check_in and 2026-12-22 as checkout
	-- Expected result: Overlapping Pending or Confirmed reservations for the same accommodation must be rejected.
	-- conflicting key value violates exclusion constraint "ex_pending_and_confirmed_not_overlap" (23P01)
	BEGIN
	
		INSERT INTO reservation(guest_id, accommodation_id,	check_in, check_out, total,	detailed_price_items, reservation_status)
		VALUES 
			(1, 2, '2026-12-15', '2026-12-19', 500,	'{}', 'Confirmed');
		
		RAISE EXCEPTION 'TEST 06 FAILED';
			
		EXCEPTION
			WHEN exclusion_violation THEN 
				RAISE NOTICE 'TEST 06 PASSED: % (%)', SQLERRM, SQLSTATE;
	END;
	
END;
$$;

-- TEST 07
-- correct insertion
-- Scenario Successful insertion Overlapping reservations for different accommodations must be accepted.
-- Taking the same accommodation from TEST 06 Accommodation id 2 has already one reservation 2026-12-18 as check_in and 2026-12-22 as checkout
-- With accommodation 03 this should pass
-- Expected result: New record inserted
BEGIN TRANSACTION;
	INSERT INTO reservation(guest_id, accommodation_id,	check_in, check_out, total,	detailed_price_items, reservation_status)
		VALUES 
			(1, 3, '2026-12-15', '2026-12-19', 500,	'{}', 'Confirmed')
	RETURNING *;
ROLLBACK;

-- TEST 08
-- correct insertion
-- Scenario Cancelled and Completed reservations must not trigger the exclusion constraint.
-- Taking the same accommodation from TEST 06 Accommodation id 2 has already one reservation 2026-12-18 as check_in and 2026-12-22 as checkout
-- With accommodation Status cancelled should be inserted
-- Expected result: New record inserted
BEGIN TRANSACTION;
	INSERT INTO reservation(guest_id, accommodation_id,	check_in, check_out, total,	detailed_price_items, reservation_status)
		VALUES 
			(1, 2, '2026-12-15', '2026-12-19', 500,	'{}', 'Cancelled')
	RETURNING *;
ROLLBACK;

-- TEST 09
-- correct insertion
-- Scenario Adjacent reservation date ranges must be accepted.
-- Taking the same accommodation from TEST 06 Accommodation id 2 has already one reservation 2026-12-18 as check_in and 2026-12-22 as checkout
-- With a check_in as 2026-12-22 which is adjacent to check_out should insert due to the open-closed interval validation
-- Expected result: New record inserted
BEGIN TRANSACTION;
	INSERT INTO reservation(guest_id, accommodation_id,	check_in, check_out, total,	detailed_price_items, reservation_status)
		VALUES 
			(1, 2, '2026-12-22', '2026-12-24', 500,	'{}', 'Confirmed')
	RETURNING *;

	SELECT * FROM reservation WHERE accommodation_id = 7;
ROLLBACK;