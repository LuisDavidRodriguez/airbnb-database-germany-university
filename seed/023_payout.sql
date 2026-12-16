-- To seed the payouts, I'm going to query the payments and run an anti-join
-- To get only those payments whose id is not in refunds the status is Succeeded and whose reservation was 'Completed'
-- This would guarantee that the payout is created from a valid payment

-- We would need to verify as well that the host_bank_account is valid
-- To derive the host_bank_account we have to traverse from payment -> reservation_id -> reservation -> accommodation_id -> accommodation -> app_user_id -> host_bank_account

WITH valid_payments AS (
	SELECT
		payment_id,
		reservation_id,
		amount,
		attempted_at
	FROM payment p
	WHERE p.payment_status = 'Succeeded'
	AND NOT EXISTS (	--anti-join
		SELECT 1
		FROM refund r
		WHERE p.payment_id = r.payment_id 
	)
	AND EXISTS (	-- semi-join
		SELECT 1
		FROM reservation res 
		WHERE p.reservation_id = res.reservation_id AND res.reservation_status = 'Completed'
	)
),
payment_and_host_bank_account AS (
	SELECT
		p.payment_id,
		a.app_user_id AS host_id,
		ba.host_bank_account_id,
		p.amount,
		res.check_out,			-- to calculate from here the processed_at and requested_at
		res.reservation_status
	FROM valid_payments p
	JOIN reservation res ON res.reservation_id = p.reservation_id
	JOIN accommodation a ON a.accommodation_id = res.accommodation_id
	JOIN host_bank_account ba ON ba.app_user_id = a.app_user_id
	WHERE ba.is_primary = TRUE AND ba.is_valid = TRUE
)
INSERT INTO payout (
	payment_id,
	host_bank_account_id,
	payout_amount,
	commission_amount,
	payout_status,
	requested_at,
	processed_at
)
SELECT 
	payment_id,
	host_bank_account_id,
	amount - ROUND(amount*0.15, 2) AS payout_amount,
	ROUND(amount * 0.15, 2)  AS commission_amount,
	CASE
	    WHEN check_out + INTERVAL '4 days' > CURRENT_TIMESTAMP
	        THEN 'Pending'
	    ELSE 'Succeeded'
	END AS payout_status,
	(
		check_out + INTERVAL '2 days'
	) AS requested_at,
	CASE
	    WHEN check_out + INTERVAL '4 days' > CURRENT_TIMESTAMP
	        THEN NULL
	    ELSE check_out + INTERVAL '4 days'
	END AS processed_at
FROM payment_and_host_bank_account;

-- I've finish! data seeding omg that was so hard...