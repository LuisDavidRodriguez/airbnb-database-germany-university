-- Create a validate function and add it into a Trigger
-- The logic for this code should do the following overall:
-- Look for the Payment record against the NEW refund is related.
-- Acquire a lock over that payment record, this will be our common synchronization point,
-- if one transaction run first, it will lock that payment record
-- if another transaction runs simultaneously and the NEW refund references to the same payment record
-- it would have to wait untill the first transaction releases the lock from that payment.
-- Only after that the transaction is able to read the refunds and calculate the available amount.

-- we have another challenge, when the refund record is inserted it works great, but when an existing record is updated?
-- We have to exclude the record being updated from the aggregation otherwise we would incorrectly reject an update
-- Let say that our original payment amount is 500EUR
-- and we have a record inserted already of 300EUR
-- our refundable amount limit is 200EUR.
-- Whenver we update the existing record from 300EUR to 350 the code will take into account the record itself and reject the update to 350 because 350 > 200
-- Therefore, for update operations we have to exclude the record to be updated
-- How to recognize when a trigger was invoked by an UPDATE operation vs an INSERT operation. Answer: TG_OP = 'UPDATE'
-- Which keyword references the old record? we now that NEW represents new record being inserted or updated. Answer: There is an OLD keyword which holds a reference of the current record!

-- Operation  | refund_to_be_excluded    | value	Result
-- -----------|--------------------------|------------------------------
-- INSERT     |	NULL                     | Include all existing refunds
-- UPDATE	    |OLD.refund_id             | Exclude only the previous version of the refund

BEGIN TRANSACTION;

CREATE FUNCTION validate_refunds_amount()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
  DECLARE 
    belonging_payment_id BIGINT;  -- This is the payment against the refund is attempted to be inserted
    original_payment_amount NUMERIC(12,2);
    available_amount_to_be_refunded NUMERIC(12,2); -- should be calculated as follows: original_Payment_amount - (aggregated_amount_of_existent_pending_refunds + aggregated_amount_of_existent_processed_refunds)
    refund_to_be_excluded BIGINT; -- When it is an UPDATE operation we will set the OLD.refund_id to be excluded from the aggregation
  BEGIN
  	-- Since failed refunds does not consume refundable balance we can safely insert it.
  	IF NEW.status = 'Failed' THEN
    	RETURN NEW;
	END IF;
	
	IF TG_OP = 'UPDATE' THEN 
		refund_to_be_excluded := OLD.refund_id;
	END IF;
  
    -- acquire the matching payment and acquire the lock.
    SELECT payment_id, amount
    INTO belonging_payment_id, original_payment_amount
    FROM payment
    WHERE payment_id = NEW.payment_id
    AND payment_status = 'Succeeded'
    FOR UPDATE; -- This line acquires the lock over the payment record!!!!! that easy! woaaa
    
    IF NOT FOUND THEN	-- FOUND is an special PL/pgSQL's boolean variable which is automatically set by PostgreSQL after executing SELECT INTO 
    RAISE EXCEPTION 'No successful payment found.'
        USING ERRCODE = '23514';
	END IF;
    
	-- Payment_id=26 has 5 refunds payment 16 -> 4, payment 46 -> 5 paymnt 33->5 payment 1 -> 1
    -- Agregate the pending and succeeded refunds amounts for that payment
    SELECT (original_payment_amount - COALESCE(SUM(amount), 0))
    INTO available_amount_to_be_refunded
    FROM refund
    WHERE payment_id = NEW.payment_id
    AND status IN('Pending', 'Processed')
    AND refund_id IS DISTINCT FROM refund_to_be_excluded; -- Exclude if is not NULL the refund to be excluded in UPDATE operations
    
    RAISE NOTICE 'paymentId: % ,payment_amount: %, available_amount_to_be_refunded: % ', belonging_payment_id, original_payment_amount, available_amount_to_be_refunded;
    
    IF NEW.amount > available_amount_to_be_refunded THEN
    	RAISE EXCEPTION 'Refund amount is greater than the available refundable amount'
    		USING ERRCODE = '23514';
   	END IF;
   	
   	-- If not exception is raised, insert the record
   	RETURN NEW;

  END;

$$;

CREATE TRIGGER trg_validate_refunds_amount
BEFORE INSERT OR UPDATE ON refund
FOR EACH ROW
EXECUTE FUNCTION validate_refunds_amount();

COMMIT;