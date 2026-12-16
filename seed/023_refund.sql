-- To seed refunds we have to consider the following business rules
-- Multiple partial refund may reference the same payment
-- and Since we only have 5 Cancelled payments in our Payment table
-- we will have to take advantage of it to produce the 20 records we need
-- I created a CTE holding sinthetic records, which can be used to control the number of refunds per payment as well as whether is Partial or Total
-- requested_at represents when the refund was requested.
-- Processed_at represents when the refund was authorized and deposited.

-- Get the Payment whose status is Succeeded and reservation status is Cancelled.
WITH payment_cancelled AS (
	SELECT
		ROW_NUMBER() OVER (ORDER BY payment_id) AS n,
		payment_id,
		payment_status,
		amount,
		attempted_at AS payment_attempted_at,
		detailed_price_items
	FROM payment p
	JOIN reservation r ON p.reservation_id = r.reservation_id 
	WHERE r.reservation_status = 'Cancelled' AND p.payment_status = 'Succeeded'
	ORDER BY amount
),
-- Synthetic refund scenarios, Since we have only 5 payments to refund, n will join and expand them to the number of refunds
synthetic_refund_data(
	n,
	status,
	type_of_refund
) AS (
	VALUES
		-- This payment will only have 1 refund for the whole amount
		(1, 'Processed', 'Total'),
		
		-- Fragments for refund n=2 for practicality I want to create another CTE which will take the amount and divide it over n equals refunds
    -- IMPORTANT, if you set 1 refund in partial All should be PARTIAL if not the refund quantity could be larger than the original AMOUNT
		(2, 'Processed', 'Partial'),
		(2, 'Processed', 'Partial'),
		(2, 'Failed', 'Partial'),
		(2, 'Processed', 'Partial'),
		
		-- Attempts for refund n=3 all Total, since they Failed and are in pending all will reflect the total quantity
		(3, 'Pending', 'Total'),
		(3, 'Failed', 'Total'),
		(3, 'Failed', 'Total'),
		(3, 'Failed', 'Total'),
		(3, 'Failed', 'Total'),
		
		-- Attempts for refund n=4 all partial the CTE should divide them evenly by the number of these items, if we were to add a 5th line the CTE would divide them by 5
		(4, 'Processed', 'Partial'),
		(4, 'Processed', 'Partial'),
		(4, 'Processed', 'Partial'),
		(4, 'Processed', 'Partial'),
		(4, 'Processed', 'Partial'),
		
		-- Attempts for refund n=5 All total but failed less the lastone
		(5, 'Failed', 'Total'),
		(5, 'Failed', 'Total'),
		(5, 'Failed', 'Total'),
		(5, 'Failed', 'Total'),
		(5, 'Processed', 'Total')
),
joined_payments_with_synthetic AS (
	SELECT
		payment_id,
		payment_attempted_at,
		amount,
		status,
		type_of_refund,
		COUNT(payment_id) OVER (PARTITION BY payment_id) AS fragments_count -- Count the number fragments, using a Window function
	FROM payment_cancelled p
	JOIN synthetic_refund_data s ON p.n = s.n
	ORDER BY payment_id
),
calculate_tota_partial_quantities AS (
	SELECT
		payment_id,
		payment_attempted_at,
		amount,
		status,
		type_of_refund,
		fragments_count,
		CASE
			WHEN type_of_refund = 'Partial' THEN (amount/fragments_count)::NUMERIC(12,2)	-- if the type of the refund given my the synthetic data is partial, we devide the amount evenly by the fragment count
			ELSE amount		-- if the refund is not partial then the whole amount is refunded
		END AS refund_amount,
		
		(
			payment_attempted_at + INTERVAL '2 days'		--Simulating that the refund was requested 5 days after the payment was attempted
		) AS requested_at,									-- Should be later than the payment attempted_at
		
		CASE
			WHEN status = 'Pending' THEN NULL		-- For the pending rufunds we do not need processed_at 
			ELSE payment_attempted_at + INTERVAL '4 days'	-- For this seeding only moving the processed time 2 days after the the request which is 2 days away from the payment attempt xD it will suffice
		END AS processed_at
		
	FROM joined_payments_with_synthetic
)
INSERT INTO refund (
	payment_id,
	amount,
	requested_at,
	processed_at,
	status
)
SELECT
	payment_id,
	refund_amount AS amount,
	requested_at,
	processed_at,
	status
FROM calculate_tota_partial_quantities;