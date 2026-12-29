-- Validate one-to-many relationship
-- SELECT
-- 	a.app_user_id AS host_id,
-- 	review.*,
-- 	reservation.*
-- FROM review
-- JOIN reservation ON review.reservation_id = reservation.reservation_id 
-- JOIN accommodation a ON a.accommodation_id  = reservation.accommodation_id;

DO $$
BEGIN

	-- TEST 01
	-- Scenario: Validate both foreign key constraints.
	-- Expected result: Insertion fails
	-- NonExistent reservation id
	-- insert or update on table "review" violates foreign key constraint "fk_reservation_id" (23503)
	BEGIN
	
		INSERT INTO review(reservation_id,	author_user_id,	comments, review_type, stars_count)
		VALUES 
			(1008,	1,	'Test comments', 'Host', 4.5);
		
		RAISE EXCEPTION 'TEST 01 FAILED';
			
		EXCEPTION
			WHEN foreign_key_violation THEN 
				RAISE NOTICE 'TEST 01 PASSED: % (%)', SQLERRM, SQLSTATE;
	END;	
	
	-- TEST 02
	-- Scenario: Validate both foreign key constraints.
	-- Nonexistent app_user_id FK
	-- Expected result: Insertion fails
	-- insert or update on table "review" violates foreign key constraint "fk_author_user_id" (23503)
	BEGIN
	
		INSERT INTO review(reservation_id,	author_user_id,	comments, review_type, stars_count)
		VALUES 
			(1,	1005,	'Test comments', 'Host', 4.5);
		
		RAISE EXCEPTION 'TEST 02 FAILED';
			
		EXCEPTION
			WHEN foreign_key_violation THEN 
				RAISE NOTICE 'TEST 02 PASSED: % (%)', SQLERRM, SQLSTATE;
	END;
	
	-- TEST 03
	-- Scenario: Validate the allowed review_type values (Accommodation, Host, Guest).
	-- Nonexistent types
	-- Expected result: Insertion fails
	-- new row for relation "review" violates check constraint "ck_review_type" (23514)
	BEGIN
	
		INSERT INTO review(reservation_id,	author_user_id,	comments, review_type, stars_count)
		VALUES 
			(1,	1,	'Test comments', 'NON_EXIS', 4.5);
		
		RAISE EXCEPTION 'TEST 03 FAILED';
			
		EXCEPTION
			WHEN check_violation THEN 
				RAISE NOTICE 'TEST 03 PASSED: % (%)', SQLERRM, SQLSTATE;
	END;
	
	-- TEST 04
	-- Scenario: Validate that stars_count is between 1 and 5.
	-- Expected result: Insertion fails
	-- new row for relation "review" violates check constraint "ck_stars_half_increment" (23514)
	BEGIN
	
		INSERT INTO review(reservation_id,	author_user_id,	comments, review_type, stars_count)
		VALUES 
			(1,	1,	'Test comments', 'Host', 8);
		
		RAISE EXCEPTION 'TEST 04 FAILED';
			
		EXCEPTION
			WHEN check_violation THEN 
				RAISE NOTICE 'TEST 04 PASSED: % (%)', SQLERRM, SQLSTATE;
	END;	
	
	-- TEST 05
	-- Scenario: Validate that stars_count accepts only increments of 0.5.
	-- Expected result: Insertion fails
	-- new row for relation "review" violates check constraint "ck_stars_half_increment" (23514)
	BEGIN
	
		INSERT INTO review(reservation_id,	author_user_id,	comments, review_type, stars_count)
		VALUES 
			(1,	1,	'Test comments', 'Host', 2.3); 	-- 2.3 value should fail
		
		RAISE EXCEPTION 'TEST 05 FAILED';
			
		EXCEPTION
			WHEN check_violation THEN 
				RAISE NOTICE 'TEST 05 PASSED: % (%)', SQLERRM, SQLSTATE;
	END;
	
	-- TEST 06
	-- Scenario: Validate the composite UNIQUE(reservation_id, review_type) constraint
	-- Expected result: Insertion fails
	-- Only one reservation_type should be allowed per reservation. 
	-- duplicate key value violates unique constraint "uq_only_one_review_type_per_accommodation" (23505)
	BEGIN
	
		INSERT INTO review(reservation_id,	author_user_id,	comments, review_type, stars_count)
		VALUES 
			(2,	1,	'Test comments', 'Host', 2.5); 	-- We know that reservation_id 2 alerady has a host review
		
		RAISE EXCEPTION 'TEST 06 FAILED';
			
		EXCEPTION
			WHEN unique_violation THEN 
				RAISE NOTICE 'TEST 06 PASSED: % (%)', SQLERRM, SQLSTATE;
	END;	
END;
$$;

ROLLBACK;

-- TEST 07
-- correct insertion
-- Scenario Adjacent reservation date ranges must be accepted.
-- Taking the same accommodation from TEST 06 Accommodation id 7 has already one reservation 2026-12-18 as check_in and 2026-12-22 as checkout
-- With a check_in as 2026-12-22 which is adjacent to check_out should insert due to the open-closed interval validation
-- Expected result: New record inserted
BEGIN TRANSACTION;
	INSERT INTO review(reservation_id,	author_user_id,	comments, review_type, stars_count)
		VALUES 
			(2,	1,	'Test comments', 'Guest', 2.5) 	-- We know that reservation_id 2 alerady has a host and Accommodation review, we should be able to add a Guest review.
	RETURNING *;

	SELECT * FROM review WHERE reservation_id = 2;
ROLLBACK;