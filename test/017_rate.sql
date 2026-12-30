-- Validate one-to-many relationship
-- SELECT
-- 	a."name",
-- 	r.*
-- FROM rate r
-- JOIN accommodation a ON a.accommodation_id = r.accommodation_id;

DO $$
BEGIN

	-- TEST 01
	-- Scenario: Nonexistent accommodation IDs must be rejected.
	-- Expected result: insert or update on table "rate" violates foreign key constraint "fk_accommodation_id" (23503)
	BEGIN
	
		INSERT INTO rate (accommodation_id, price, rate_type, valid_from, valid_to)
		VALUES (1005, 150, 'Weekend', NULL, NULL);
		
		-- This line shouldn't be reached by the postgree engine.
		RAISE EXCEPTION 'TEST 01 FAILED';
			
		EXCEPTION
			WHEN foreign_key_violation THEN 
				RAISE NOTICE 'TEST 01 PASSED: % (%)', SQLERRM, SQLSTATE;
	END;
	
	-- TEST 02
	-- Scenario: Validate positive prices and allowed rate types.
	-- Nonpositive prices and invalid rate types must be rejected.
	-- Expected result: new row for relation "rate" violates check constraint "ck_price_greater_than_0" (23514)
	BEGIN
	
		INSERT INTO rate (accommodation_id, price, rate_type, valid_from, valid_to)
		VALUES (6, -50, 'Weekend', NULL, NULL);
		
		-- This line shouldn't be reached by the postgree engine.
		RAISE EXCEPTION 'TEST 02 FAILED';
			
		EXCEPTION
			WHEN check_violation THEN 
				RAISE NOTICE 'TEST 02 PASSED: % (%)', SQLERRM, SQLSTATE;
	END;
	
	-- TEST 03
	-- Scenario: Validate conditional date range constraints.
	-- Standard and Weekend rates cannot have date ranges.
	-- new row for relation "rate" violates check constraint "ck_valid_to_greater_than_valid_from" (23514)
	-- I'm noticing that because I added the validation for NULLITY of Weekend and Standard in the same check constrint the message might be misleading
	-- I might need to split the constraint to geta better naming. 
	BEGIN
	
		INSERT INTO rate (accommodation_id, price, rate_type, valid_from, valid_to)
		VALUES (6, 150, 'Weekend', '2026-11-17', '2026-11-20');
		
		-- This line shouldn't be reached by the postgree engine.
		RAISE EXCEPTION 'TEST 03 FAILED';
			
		EXCEPTION
			WHEN check_violation THEN 
				RAISE NOTICE 'TEST 03 PASSED: % (%)', SQLERRM, SQLSTATE;
	END;
	
	-- TEST 04
	-- Scenario: Validate conditional date range constraints.
	-- Standard and Weekend rates cannot have date ranges.
	-- new row for relation "rate" violates check constraint "ck_valid_to_greater_than_valid_from" (23514)
	-- I'm noticing that because I added the validation for NULLITY of Weekend and Standard in the same check constrint the message might be misleading
	-- I might need to split the constraint to geta better naming. 
	BEGIN
	
		INSERT INTO rate (accommodation_id, price, rate_type, valid_from, valid_to)
		VALUES (6, 150, 'Standard', '2026-11-17', '2026-11-20');
		
		-- This line shouldn't be reached by the postgree engine.
		RAISE EXCEPTION 'TEST 04 FAILED';
			
		EXCEPTION
			WHEN check_violation THEN 
				RAISE NOTICE 'TEST 04 PASSED: % (%)', SQLERRM, SQLSTATE;
	END;
	
	-- TEST 05
	-- Scenario: Validate nonExistent rate_type 
	-- Expected result: new row for relation "rate" violates check constraint "ck_rate_type_in_allowed_types" (23514)
	BEGIN
	
		INSERT INTO rate (accommodation_id, price, rate_type, valid_from, valid_to)
		VALUES (6, 150, 'N_EXISTENT', NULL, NULL);
		
		-- This line shouldn't be reached by the postgree engine.
		RAISE EXCEPTION 'TEST 05 FAILED';
			
		EXCEPTION
			WHEN check_violation THEN 
				RAISE NOTICE 'TEST 05 PASSED: % (%)', SQLERRM, SQLSTATE;
	END;
	
	-- TEST 06
	-- Scenario: Validate partial unique indexes for Weekend rates.
	-- Duplicate Standard or Weekend rates per accommodation must be rejected
	-- Expected result: duplicate key value violates unique constraint "uq_only_one_rate_type_per_accommodation" (23505)
	BEGIN
	
		INSERT INTO rate (accommodation_id, price, rate_type, valid_from, valid_to)
		VALUES (6, 150, 'Weekend', NULL, NULL);
		
		-- This line shouldn't be reached by the postgree engine.
		RAISE EXCEPTION 'TEST 06 FAILED';
			
		EXCEPTION
			WHEN unique_violation THEN 
				RAISE NOTICE 'TEST 06 PASSED: % (%)', SQLERRM, SQLSTATE;
	END;
	
	-- TEST 07
	-- Scenario: Validate partial unique indexes for Standard rates.
	-- Duplicate Standard or Weekend rates per accommodation must be rejected
	-- Expected result: duplicate key value violates unique constraint "uq_only_one_rate_type_per_accommodation" (23505)
	BEGIN
	
		INSERT INTO rate (accommodation_id, price, rate_type, valid_from, valid_to)
		VALUES (6, 150, 'Standard', NULL, NULL);
		
		-- This line shouldn't be reached by the postgree engine.
		RAISE EXCEPTION 'TEST 07 FAILED';
			
		EXCEPTION
			WHEN unique_violation THEN 
				RAISE NOTICE 'TEST 07 PASSED: % (%)', SQLERRM, SQLSTATE;
	END;
	
	-- TEST 08
	-- Scenario: Validate the GiST exclusion constraint for Special rates.
	-- Overlapping Special rates for the same accommodation must be rejected.
	-- Expected result: conflicting key value violates exclusion constraint "ex_special_rates_no_overlap" (23P01)
	BEGIN
	
		-- Accommodation id 6 has already an Special rate from 2027-10-01 to 2027-10-08
		INSERT INTO rate (accommodation_id, price, rate_type, valid_from, valid_to)
		VALUES (6, 150, 'Special', '2027-10-03', '2027-10-09');
		
		-- This line shouldn't be reached by the postgree engine.
		RAISE EXCEPTION 'TEST 08 FAILED';
			
		EXCEPTION
			WHEN exclusion_violation THEN 
				RAISE NOTICE 'TEST 08 PASSED: % (%)', SQLERRM, SQLSTATE;
	END;
	
	-- TEST 09
	-- Scenario: Validate the GiST exclusion constraint for Special rates.
	-- Overlapping Special rates for the same accommodation must be rejected.
	-- Expected result: conflicting key value violates exclusion constraint "ex_special_rates_no_overlap" (23P01)
	BEGIN
	
		-- Accommodation id 6 has already an Special rate from 2027-10-01 to 2027-10-08
		INSERT INTO rate (accommodation_id, price, rate_type, valid_from, valid_to)
		VALUES (6, 150, 'Special', '2027-09-29', '2027-10-02');
		
		-- This line shouldn't be reached by the postgree engine.
		RAISE EXCEPTION 'TEST 09 FAILED';
			
		EXCEPTION
			WHEN exclusion_violation THEN 
				RAISE NOTICE 'TEST 09 PASSED: % (%)', SQLERRM, SQLSTATE;
	END;
		
END;
$$;

-- TEST 10
-- Scenario: Valid rates, Weekend rate type should be inserted
-- Since all current accommodations have a Weekend rate I'm going to insert first and accommodation.
-- and use its newly generated ID to insert the Weekend rate.
-- Expected result: A weekend rate for a new accommodation shuld be accepted.
BEGIN TRANSACTION;
	WITH insert_new_accommodation AS (
		INSERT INTO accommodation(
		    app_user_id,
		    parent_accommodation_id,
		    name,
		    description,
		    size_square_meters,
		    rooms_count,
		    beds_count,
		    bathroom_count,
		    floor
		)
		VALUES
			(1, NULL, 'New valid Parent accommodation', 'New valid parent accommodation', 3.2, 1, 1, 1, 0)
		RETURNING accommodation_id
	)

	INSERT INTO rate (accommodation_id, price, rate_type, valid_from, valid_to)
	SELECT
		accommodation_id,
		150 AS price,
		'Weekend' AS rate_type,
		NULL AS valid_from,
		NULL AS valid_to
	FROM insert_new_accommodation
	RETURNING *;

ROLLBACK;

-- TEST 11
-- Scenario: Valid rates, Standard Rate
-- Add a new accommodation first and use its newly generated ID to insert the Standard rate.
-- Since all current accommodations have a Weekend rate I'm going to insert first and accommodation.
-- and use its newly generated ID to insert the Weekend rate.
-- Expected result: A Standard rate for a new accommodation shuld be accepted.
BEGIN TRANSACTION;
	WITH insert_new_accommodation AS (
		INSERT INTO accommodation(
		    app_user_id,
		    parent_accommodation_id,
		    name,
		    description,
		    size_square_meters,
		    rooms_count,
		    beds_count,
		    bathroom_count,
		    floor
		)
		VALUES
			(1, NULL, 'New valid Parent accommodation', 'New valid parent accommodation', 3.2, 1, 1, 1, 0)
		RETURNING accommodation_id
	)

	INSERT INTO rate (accommodation_id, price, rate_type, valid_from, valid_to)
	SELECT
		accommodation_id,
		150 AS price,
		'Standard' AS rate_type,
		NULL AS valid_from,
		NULL AS valid_to
	FROM insert_new_accommodation
	RETURNING *;

ROLLBACK;

-- TEST 12
-- Scenario: Valid rates, Special Rate
-- Accommodation id 6 has already an Special rate from 2027-10-01 to 2027-10-08
-- I should be able to insert a range with adjacent valid_from 2027-10-08 to 2027-10-12
-- Remember it is a half open interval, therefore having the same valid_to day 8 shouldn't conflict. 
-- Expected result: A Special rate for a new accommodation shuld be accepted.
BEGIN TRANSACTION;
	INSERT INTO rate (accommodation_id, price, rate_type, valid_from, valid_to)
		VALUES (6, 450, 'Special', '2027-10-08', '2027-10-12');
	
	SELECT * FROM rate WHERE accommodation_id = 6;
	

ROLLBACK;