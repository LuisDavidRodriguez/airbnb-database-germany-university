-- To enforce this validation I need to know the reservation check_in_at timestampt
-- While attempting to add a payout we want it to reference a Succeeded payment
-- Then we will add the payout
-- reject the operation if checked_in_at is NULL but only when updating or inserting a Succeeded payout status.
-- We allow payments to be inserted for Pending or Failed states.
-- I needed help, but after digging I discover that I can use the PL/pgSQL block, the one I used for my testings
-- and use it to create a function wich will be attached to a trigger, this trigger will run whenever a new record is inserted or updated.

BEGIN TRANSACTION;

CREATE FUNCTION validate_payout_timing()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
  DECLARE
  	-- I can declare some variables that will be filled and used for the IF cases
    arrival_timestamp TIMESTAMPTZ;
    elapsed_time INTERVAL;
  BEGIN
  -- I want to validate just succeeded payouts, and allow pending payouts
  IF NEW.payout_status <> 'Succeeded' THEN
  	RETURN NEW;	-- NEW keyword represents the record being in serted
  END IF;
  
 
  	WITH reservation_arrival AS (
  		SELECT
	      p.reservation_id,
	      p.amount,
	      r.check_in,
	      r.checked_in_at
	    FROM payment p
	    JOIN reservation r ON p.reservation_id = r.reservation_id
	    WHERE
	    	p.payment_id = NEW.payment_id -- NEW keyword represents the record being in serted
	    	AND p.payment_status = 'Succeeded'
  	)

	-- Asing the values from our CTE to the variables
  	SELECT checked_in_at
  	INTO arrival_timestamp
  	FROM reservation_arrival;  	
  	 
  	-- Validate if the guest has already checked in if not we cannot process a payout
  	IF arrival_timestamp IS NULL THEN
  		RAISE EXCEPTION 'No valid guest arrival found.'
        USING ERRCODE = '23514';
  	END IF;
  	
  	-- Calculate and assign the elapsed time
  	elapsed_time := NEW.processed_at - arrival_timestamp;
  	
  	RAISE NOTICE 'Arrival timestamp: %, Elapsed time: %', arrival_timestamp, elapsed_time;
  	
  	IF elapsed_time < INTERVAL '24 hours' THEN 
  			RAISE EXCEPTION 'Payout rejected: fewer than 24 hours have elapsed.'
   				USING ERRCODE = '23514'; -- we can rise a code to make it compatible with our testing methodology
  	END IF;
  	
  	-- If no exception is raised, this line returns the record to be inserted
  	RETURN NEW;

  END;
$$;

CREATE TRIGGER trg_validate_payout_timing
BEFORE INSERT OR UPDATE ON payout			-- run the function when inserting or updating records
FOR EACH ROW EXECUTE FUNCTION validate_payout_timing();

COMMIT;