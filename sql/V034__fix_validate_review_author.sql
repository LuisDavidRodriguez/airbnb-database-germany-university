-- Through the process of testing a newly created data base
-- I came accros that test 01 in test\019_review.sql
-- fails with a insertion of 1008 which is a nonexistent Review
-- Should have been caught by fk_violation constraint
-- but instead it was returnig ERROR: The reservation_status is not completed
-- Which indicates our trigger function logic is catching that error.

CREATE OR REPLACE FUNCTION validate_review_author()
RETURNS TRIGGER
LANGUAGE plpgsql

AS $$
	DECLARE
		allowed_author_id BIGINT;
	BEGIN

    -- These early return are the fix
    -- If the reservation_id does not exists it returns the NEW record where the check constraints
    -- should catch the fk_violation
    IF NOT EXISTS (
        SELECT 1
        FROM reservation
        WHERE reservation_id = NEW.reservation_id
    ) THEN
        RETURN NEW;
    END IF;

    IF NOT EXISTS (
          SELECT 1
          FROM app_user
          WHERE app_user_id = NEW.author_user_id
      ) THEN
          RETURN NEW;
      END IF;


		IF NEW.review_type = 'Guest' THEN
			-- get the host from accommodation
			SELECT
				app_user_id INTO allowed_author_id
			FROM reservation r
			JOIN accommodation a ON r.accommodation_id = a.accommodation_id
			WHERE r.reservation_id = NEW.reservation_id
			AND r.reservation_status = 'Completed';		
		ELSE 
		-- get the guest from reservation
			SELECT 
				guest_id INTO allowed_author_id
			FROM reservation r
			WHERE r.reservation_id = NEW.reservation_id
			AND r.reservation_status = 'Completed';
		END IF;
		
		IF NOT FOUND THEN -- FOUND is an special PL/pgSQL's boolean variable which is automatically set by PostgreSQL after executing SELECT INTO 
			RAISE EXCEPTION 'The reservation_status is not completed'
				USING ERRCODE = '23514';
		END IF;
		
		IF NEW.author_user_id IS DISTINCT FROM allowed_author_id THEN
			RAISE EXCEPTION 'Author_id for a <<%>> review_type is not allowed', NEW.review_type
				USING ERRCODE = '23514';
		END IF;

		RETURN NEW;
	END;
$$;
