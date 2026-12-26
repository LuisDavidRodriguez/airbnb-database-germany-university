-- To address this validation, I’d need another Trigger function,
-- this function should be invoked at insertion and update time, the author_id depends on review type
-- If the review type is Accommodation OR Host, the Trigger function would have to validate the author_id against the Reservation table guest_id.
-- If the review type is Guest, the Trigger function should get the app_user_id in Accommodation 
-- traversing a join from review -> reservation -> accommodation and validate it.
-- Only the Host is allowed to review the Guest.
-- We also enforced the invariant where only Completed reservations can have reviews.

BEGIN TRANSACTION;


CREATE FUNCTION validate_review_author()
RETURNS TRIGGER
LANGUAGE plpgsql

AS $$
	DECLARE
		allowed_author_id BIGINT;
	BEGIN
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

CREATE TRIGGER trq_validate_review_author
BEFORE INSERT OR UPDATE ON review
FOR EACH ROW
EXECUTE FUNCTION validate_review_author();


COMMIT;