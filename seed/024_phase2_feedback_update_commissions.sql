-- This feedback request involves updating 3 Entities seeding data RESERVATION, PAYMENT, and PAYOUT
-- To address the commissions feedback 3% for the hosts and 10% for guests, instead of modifying the original refund seeding
-- or deleting the seeded info form tables I'm going to run this update document, in one Transaction I'll run and update
-- reservation, payment and payout.
-- I need to take care of idempotency, instead of calculating the new total as total = total * 1.10 which would affect the total if thisscript is executed more than once.
-- I'll take the JSON detailed_price_items as the source of truth to calculate and update the total.
-- RESERVATION, I'll leverage our detailed_price_items so as to not modify the schema, the host would have to pay 10% more of the reservation if the reservation is 1000 we will add an item called guestCommission for 100
-- The host commission would be 3% of the original 1000 total being 30.
-- Finally we will recalculate the total adding the 100 of guest commission giving 1100.

-- PAYMENT, Use the updated reservation total as the payment amount.

-- PAYOUT update payouts, using the new commission amount, original reservation 1100, commission 100 from guest + 30 from host = 130
-- Payout to the host, 1100 (amount) - 30 (hostCommission) - 100 (guestCommission).

-- STEP 1: Update reservation commissions
  WITH create_json_commission_fee AS (
	SELECT 
	reservation_id,
	JSON_BUILD_OBJECT(
		'type', 'guest_commission',
		'amount', ROUND(total * 0.1, 2)::TEXT
	)
	AS json_commission_fee
	FROM reservation r
	WHERE NOT EXISTS (	-- for idempotency, if this CTE were to be runed more than once, it would detect that the fees array already have a guest_commission item and do not generate a new one.
      SELECT 1
      FROM jsonb_array_elements(r.detailed_price_items -> 'fees') AS fee
      WHERE fee ->> 'type' = 'guest_commission'
	  )
  ),
  -- Update the existing detailed_price_items JSON
  updated_detailed_price_item_json AS (
    SELECT
    c.reservation_id,
    JSONB_BUILD_OBJECT(
        'currency', r.detailed_price_items ->> 'currency', -- use ->> when we want to extrct and convert in text
        'nights', r.detailed_price_items -> 'nights', -- use -> when we want to extract an array
        'fees', r.detailed_price_items -> 'fees' || JSONB_BUILD_ARRAY(c.json_commission_fee) -- we can use the || concatenation operator to concatenate two arrays! woaoo
      ) AS detailed_price_items
    FROM create_json_commission_fee c
    JOIN reservation r ON c.reservation_id = r.reservation_id
  ),
  recalculated_total AS (
    SELECT
    u.reservation_id,
    SUM((item ->> 'amount')::NUMERIC(12, 2))AS new_total
    FROM updated_detailed_price_item_json u
    CROSS JOIN LATERAL JSONB_ARRAY_ELEMENTS(	-- to be able to use aggregation functions like SUM we need to convert the JSON items into rows or records, use cross JOIN LATERAL to "expand" each detailed_price_items, then we end up with an intermediate result of multiple records with the same reservation_id one for each item in the joined array
      (u.detailed_price_items -> 'nights') || (u.detailed_price_items -> 'fees') -- concatenate both arrays using || operator
    ) AS item
    GROUP BY u.reservation_id
  )

-- STEP 1: Reservation update: Extend the detailed_price_items JSONB structure with a guest commission
  UPDATE reservation r
  SET 
    total = t.new_total,
    detailed_price_items = u.detailed_price_items
  FROM recalculated_total t
  JOIN updated_detailed_price_item_json u ON t.reservation_id = u.reservation_id 
  WHERE r.reservation_id  = t.reservation_id;
  --RETURNING *;
  -- Commented to not flood the PowerShell console

-- STEP 2: Reconcile payments amounts
UPDATE payment p
SET amount = r.total
FROM reservation r
WHERE p.reservation_id  = r.reservation_id AND p.amount IS DISTINCT FROM r.total; -- if the idempotency implemented in updating the price items, we don't want to update anything

--RETURNING *;
-- Commented to not flood the PowerShell console

-- STEP 4: Recalculate host commissions and payouts
-- I'm going to use the view vw_reservation_pricing this uses the agregated and clasified totals from the JSON object
-- To join it correctly I have to join with payment get the reservation ID
UPDATE payout
SET
	payout_amount = (v.subtotal - ROUND(v.subtotal * 0.03, 2)), 			-- The payout amount to be transfered to the host is the subtotal (nights + other_fees) - host commission (3%)
	commission_amount = (v.guest_commission + ROUND(v.subtotal * 0.03, 2))  -- The app commission is calculated from the guest_commission + hostCommission (3%)
FROM vw_reservation_pricing v                                              -- This view have the reservation_id
JOIN payment p ON p.reservation_id = v.reservation_id                      -- I need payment to relate the view with the payment_id and then update payout using the payment_id
WHERE payout.payment_id = p.payment_id;

-- RETURNING payout.*;
-- Commented to not flood the PowerShell console
