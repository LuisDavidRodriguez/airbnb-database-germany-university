DO $$
	BEGIN
	
		-- TEST 01
		-- Validate our trigger trg_validate_review_author
		-- Scenario: Unrleated author_id attempts to review the HOST review_type = "Host"
		-- Expected result:
		-- Refund rejected Unrelated user cannot issue reviews.
		--Author_id for a <<Host>> review_type is not allowed (23514)
		BEGIN
			-- reservation_id = 2 has a guest_id = 12, status = Completed, accommodation_id = 6 and host_id = 1
--			SELECT 
--				r.reservation_id,
--				r.guest_id,
--				r.accommodation_id,
--				r.reservation_status,
--				a.app_user_id as host_id
--			FROM reservation r
--			JOIN accommodation a ON r.accommodation_id = a.accommodation_id  
--			WHERE r.reservation_id = 2;
			
			-- The trigger shuld stop this review because author_id = 5 is not the guest_id of the reservation
			INSERT INTO review(reservation_id,	author_user_id,	comments, review_type, stars_count)
				VALUES 
					(2,	5,	'Test comments', 'Host', 2.5);
			
			-- This line shouldn't be reached by the postgree engine.
			RAISE EXCEPTION 'TEST 01 FAILED';
			
		EXCEPTION
			WHEN check_violation THEN 
				RAISE NOTICE 'TEST 01 PASSED: % (%)', SQLERRM, SQLSTATE;
			
		
		END;
		
		-- TEST 02
		-- Validate our trigger trg_validate_review_author
		-- Scenario: Host attempts to review the its own accommodation review_type = "Accommodaton"
		-- Expected result:
		-- Refund rejected Host cannot issue own Accommodation reviews
		-- Author_id for a <<Accommodation>> review_type is not allowed (23514)
		BEGIN
			-- reservation_id = 2 has a guest_id = 12, status = Completed, accommodation_id = 6 and host_id = 1
			
			-- The trigger shuld stop this review because author_id = 1 is the Host
			INSERT INTO review(reservation_id,	author_user_id,	comments, review_type, stars_count)
				VALUES 
					(2,	1,	'Test comments', 'Accommodation', 2.5);
			
			-- This line shouldn't be reached by the postgree engine.
			RAISE EXCEPTION 'TEST 02 FAILED';
			
		EXCEPTION
			WHEN check_violation THEN 
				RAISE NOTICE 'TEST 02 PASSED: % (%)', SQLERRM, SQLSTATE;		
		END;	
		
		
		-- TEST 03
		-- Validate our trigger trg_validate_review_author
		-- Scenario: Guest attempts to review themselves accommodation review_type = "Guest"
		-- Expected result:
		-- Refund rejected Guest cannot issue a review for themseleves
		-- Author_id for a <<Guest>> review_type is not allowed (23514)
		BEGIN
			-- reservation_id = 2 has a guest_id = 12, status = Completed, accommodation_id = 6 and host_id = 1
			
			-- The trigger shuld stop this review because author_id = 12 is the Guest
			INSERT INTO review(reservation_id,	author_user_id,	comments, review_type, stars_count)
				VALUES 
					(2,	12,	'Test comments', 'Guest', 2.5);
			
			-- This line shouldn't be reached by the postgree engine.
			RAISE EXCEPTION 'TEST 03 FAILED';
			
		EXCEPTION
			WHEN check_violation THEN 
				RAISE NOTICE 'TEST 03 PASSED: % (%)', SQLERRM, SQLSTATE;		
		END;	
		
		-- TEST 04
		-- Validate our trigger trg_validate_review_author
		-- Scenario: Guest attempts to review a reservation not Completed
		-- Expected result:
		-- Refund rejected, Reviews can only be committed against Completed reservations
		-- The reservation_status is not completed (23514)
		BEGIN

			-- reservation_id = 1 has a guest_id = 16, status = Cancelled, accommodation_id = 6 and host_id = 1
--			SELECT 
--				r.reservation_id,
--				r.guest_id,
--				r.accommodation_id,
--				r.reservation_status,
--				a.app_user_id as host_id
--			FROM reservation r
--			JOIN accommodation a ON r.accommodation_id = a.accommodation_id  
--			WHERE r.reservation_id = 1;
			
			-- The trigger shuld stop this review
			-- the author_id 16 is correct, the review type Host is correct
			-- but we know that reservation  1 is Cancelled
			INSERT INTO review(reservation_id,	author_user_id,	comments, review_type, stars_count)
				VALUES 
					(1,	16,	'Test comments', 'Host', 2.5);
			
			-- This line shouldn't be reached by the postgree engine.
			RAISE EXCEPTION 'TEST 04 FAILED';
			
		EXCEPTION
			WHEN check_violation THEN 
				RAISE NOTICE 'TEST 04 PASSED: % (%)', SQLERRM, SQLSTATE;		
		END;	
		
		-- TEST 05
		-- Validate our trigger trg_validate_review_author
		-- Scenario: UPDATE attempt to Update a previously valid added Review with an invalid author_id
		-- Expected result:
		-- Refund rejected, UPDATES should follow the same validation as INSERTS
		-- Author_id for a <<Accommodation>> review_type is not allowed (23514)
		BEGIN

			-- From TEST 1 we know that
			-- reservation_id = 2 has a guest_id = 12, status = Completed, accommodation_id = 6 and host_id = 1
			
			-- We need to get a valid review to that reservation
			-- From this we know that reservation_id = 2 has 2 reviews of type Accommodation and Host 
			-- We will use the Accommodation type it has
			-- review_id = 2, reservation_id = 2, author_user_id = 12, review_type = Accommodation
--			SELECT *
--			FROM review r
--			WHERE r.reservation_id = 2;
			
			-- The trigger shuld stop this review
			-- the Updating the author_id from 12 to 16 which is an unrelated user should fail.
			UPDATE review r
			SET	author_user_id =  16
			WHERE r.reservation_id = 2 AND r.review_type = 'Accommodation';
			
			-- This line shouldn't be reached by the postgree engine.
			RAISE EXCEPTION 'TEST 05 FAILED';
			
		EXCEPTION
			WHEN check_violation THEN 
				RAISE NOTICE 'TEST 05 PASSED: % (%)', SQLERRM, SQLSTATE;		
		END;	
	
	END;
	
$$;

-- TEST 09
-- Validate our trigger trg_validate_review_author
-- Scenario: Valid reviews, Guest reviws the Accommodation and Host, Host reviews Guest
-- Expected result:
-- Insertion allowed
-- I need to insert a new reservation to test these scenarios correctly
BEGIN TRANSACTION;
	DO $$
		DECLARE
		variable_accommodation_id BIGINT := 7; -- I can select any accommodation id I like here
		guest_id BIGINT := 12;					-- I can choose any user
		inserted_reservation_id BIGINT;			--This will be filled when an reservation is inserted
		host_id BIGINT;							-- This will be filled from the selected accommodation
		inserted_review review%ROWTYPE; -- We will insert here the return of each insertion
		BEGIN
			-- Select the host_id from the accommodation
			SELECT app_user_id INTO host_id FROM accommodation WHERE accommodation_id = variable_accommodation_id;
			-- Insert a reservation;
			INSERT INTO reservation(guest_id, accommodation_id,	check_in, check_out, total,	detailed_price_items, reservation_status)
			VALUES 
				(guest_id, variable_accommodation_id, '2026-12-22', '2026-12-24', 500,	'{}', 'Completed')
			RETURNING reservation_id INTO inserted_reservation_id;
			
			
			
			-- TESTS
			-- Guest Reviews Accommodation		
			INSERT INTO review(reservation_id,	author_user_id,	comments, review_type, stars_count)
				VALUES 
					(inserted_reservation_id,	guest_id,	'Review from Guest to Accommodation', 'Accommodation', 2.5)
			RETURNING * INTO inserted_review;
			RAISE NOTICE 'Review inserted: %', inserted_review;
			
			-- Guest reviews Host		
			INSERT INTO review(reservation_id,	author_user_id,	comments, review_type, stars_count)
				VALUES 
					(inserted_reservation_id,	guest_id,	'Review from Guest to Host', 'Host', 2.5)
			RETURNING * INTO inserted_review;
			RAISE NOTICE 'Review inserted: %', inserted_review;
			
			-- Host reviews Guest		
			INSERT INTO review(reservation_id,	author_user_id,	comments, review_type, stars_count)
				VALUES 
					(inserted_reservation_id,	host_id,	'Review from Host to Guest', 'Guest', 2.5)
			RETURNING * INTO inserted_review;
			RAISE NOTICE 'Review inserted: %', inserted_review;
		END;
	$$;
ROLLBACK;