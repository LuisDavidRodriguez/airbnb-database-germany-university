-- This view gets the values from the JSON detailed_price_items for each accommodation
-- and clasifies them, would be really helpful to get the financial reports and host commissions calculator
CREATE VIEW vw_reservation_pricing AS 
WITH guest_commissions_per_reservation AS ( -- Sum guest_commissions per reservation id
	SELECT
    r.reservation_id,
    SUM((fee ->> 'amount')::NUMERIC(12, 2)) AS guest_commission		-- You should have only one guest_commission item per reservation but just in case I SUM them
	FROM reservation r
	CROSS JOIN LATERAL JSONB_ARRAY_ELEMENTS(
	    r.detailed_price_items -> 'fees'
	) AS fee
	WHERE fee ->> 'type' = 'guest_commission'
	GROUP BY r.reservation_id
),
-- Sum all other fees which are not guest_commissions
other_fees_per_reservation AS (
	SELECT
    r.reservation_id,
    SUM((fee ->> 'amount')::NUMERIC(12, 2)) AS other_fees
	FROM reservation r
	CROSS JOIN LATERAL JSONB_ARRAY_ELEMENTS(
	    r.detailed_price_items -> 'fees'
	) AS fee
	WHERE fee ->> 'type' <> 'guest_commission'
	GROUP BY r.reservation_id
),
-- Sum the night totals
nights_total AS (
	SELECT
    r.reservation_id,
    SUM((nights ->> 'amount')::NUMERIC(12, 2)) AS nights_total
	FROM reservation r
	CROSS JOIN LATERAL JSONB_ARRAY_ELEMENTS(
	    r.detailed_price_items -> 'nights'
	) AS nights
	GROUP BY r.reservation_id
)
-- I need to join my three CTEs with reservation but since some columns could be NULL for example if there no exist any cleaning fee or guest_commission
-- I'd get null, better to use COALESCE to get 0 in that case
SELECT
	r.reservation_id,
	COALESCE(g.guest_commission, 0) AS guest_commission,
    COALESCE(o.other_fees, 0) AS other_fees,
    COALESCE(n.nights_total, 0) AS nights_total,
    COALESCE(n.nights_total, 0) + COALESCE(o.other_fees, 0) AS subtotal,
	r.total
FROM reservation r
LEFT JOIN guest_commissions_per_reservation g ON r.reservation_id = g.reservation_id
LEFT JOIN other_fees_per_reservation o ON r.reservation_id = o.reservation_id
LEFT JOIN nights_total n ON r.reservation_id = n.reservation_id;