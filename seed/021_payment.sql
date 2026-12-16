-- To seed a payment, it has to be based on the reservation total and with a payment_method_id.
-- I need to Query the reservations and join guest_id with payment_method app_user_id
-- We will create some synthetic payments that have to be joined using ROW_NUMBER

WITH joined_reservation_and_payment_mothod AS (
	SELECT
		pm.payment_method_id,
		res.reservation_id,
		res.reservation_status,
		res.total,
		res.detailed_price_items ->> 'currency' AS currency
	FROM reservation res
	JOIN payment_method pm ON res.guest_id = pm.app_user_id
),
completed_confirmed_or_cancelled_reservations AS (
	SELECT
	*,
	ROW_NUMBER() OVER (ORDER BY reservation_id) AS n
	FROM joined_reservation_and_payment_mothod
	WHERE reservation_status IN ('Completed', 'Confirmed', 'Cancelled')
	ORDER BY reservation_id		--Changing the order would affect how the syntetic records would be joined
),
-- Thes synthetic data only holds possible payments according to reservation status completed, cancelled, confirmed
-- A Completed, Confirmed, and Cancelled reservations can have Succeeded payments or Failed and subsequently Succeeded
synthetic_successful_payments (
    n,
    attempt_number,
    payment_status,
    failure_code,
    attempted_at
) AS (
    VALUES
        -- Successful payments
        (1,  1, 'Succeeded', NULL, TIMESTAMPTZ '2026-11-10 10:00:00+00'),
        (2,  1, 'Succeeded', NULL, '2026-10-29 10:00:00+00'),
        (3,  1, 'Succeeded', NULL, '2026-09-03 11:30:00+00'),
        (4,  1, 'Succeeded', NULL, '2026-12-10 14:20:00+00'),
        (5,  1, 'Succeeded', NULL, '2026-12-10 09:15:00+00'),
        (6,  1, 'Succeeded', NULL, '2026-12-10 16:40:00+00'),
        (7,  1, 'Succeeded', NULL, '2026-11-05 13:25:00+00'),
        (8,  1, 'Succeeded', NULL, '2026-09-08 12:10:00+00'),
        (9,  1, 'Succeeded', NULL, '2026-12-11 10:30:00+00'),
        (10, 1, 'Succeeded', NULL, '2026-11-12 15:00:00+00'),
        (11, 1, 'Succeeded', NULL, '2026-09-11 17:20:00+00'),
        (12, 1, 'Succeeded', NULL, '2026-12-12 11:45:00+00'),
        (13, 1, 'Succeeded', NULL, '2026-11-24 09:30:00+00'),
        (14, 1, 'Succeeded', NULL, '2026-12-02 14:15:00+00'),
        (15, 1, 'Succeeded', NULL, '2026-09-17 16:50:00+00'),
        (16, 1, 'Succeeded', NULL, '2026-12-12 10:20:00+00'),
        (17, 1, 'Succeeded', NULL, '2026-12-13 11:10:00+00'),
        (18, 1, 'Succeeded', NULL, '2026-09-25 15:40:00+00'),
        (19, 1, 'Succeeded', NULL, '2026-12-11 18:00:00+00'),
        (20, 1, 'Succeeded', NULL, '2026-10-02 09:45:00+00'),
        (21, 1, 'Succeeded', NULL, '2026-12-12 12:30:00+00'),
        (22, 1, 'Succeeded', NULL, '2026-12-08 13:15:00+00'),
        (23, 1, 'Succeeded', NULL, '2026-10-07 16:00:00+00'),
        (24, 1, 'Succeeded', NULL, '2026-12-12 17:35:00+00'),
        (25, 1, 'Succeeded', NULL, '2026-12-14 10:50:00+00'),
        (26, 1, 'Succeeded', NULL, '2026-10-14 14:25:00+00'),
        (27, 1, 'Succeeded', NULL, '2026-12-14 15:15:00+00'),
        (28, 1, 'Succeeded', NULL, '2026-10-16 11:20:00+00'),
        (29, 1, 'Succeeded', NULL, '2026-12-10 12:45:00+00'),
        (30, 1, 'Succeeded', NULL, '2026-10-25 16:00:00+00'),
        (31, 1, 'Succeeded', NULL, '2026-12-13 13:30:00+00'),
        (32, 1, 'Succeeded', NULL, '2026-10-30 10:15:00+00'),
        (33, 1, 'Succeeded', NULL, '2026-12-12 14:40:00+00'),
        (34, 1, 'Succeeded', NULL, '2026-11-05 17:50:00+00'),
        (35, 1, 'Succeeded', NULL, '2026-11-12 09:10:00+00'),
        (36, 1, 'Succeeded', NULL, '2026-12-14 11:25:00+00'),
        (37, 1, 'Succeeded', NULL, '2026-11-18 15:30:00+00'),
        (38, 1, 'Succeeded', NULL, '2026-12-11 16:15:00+00'),
        (39, 1, 'Succeeded', NULL, '2026-12-12 12:00:00+00'),
        (40, 1, 'Succeeded', NULL, '2026-11-24 14:50:00+00'),
        (41, 1, 'Succeeded', NULL, '2026-11-27 10:40:00+00'),
        (42, 1, 'Succeeded', NULL, '2026-12-14 13:20:00+00'),

        -- Failed attempts preceding successful payments
        (2,  0, 'Failed', 'TIMEOUT',   '2026-10-29 09:55:00+00'),
        (10, 0, 'Failed', 'INS_FUNDS', '2026-11-12 14:30:00+00'),
        (13, 0, 'Failed', 'DECLINED',  '2026-11-24 09:20:00+00'),
        (19, 0, 'Failed', 'DECLINED',  '2026-12-11 17:50:00+00'),
        (30, 0, 'Failed', 'TIMEOUT',   '2026-10-25 15:58:00+00'),
        (37, 0, 'Failed', 'INS_FUNDS', '2026-11-18 14:45:00+00'),
        (39, 0, 'Failed', 'TIMEOUT',   '2026-12-12 11:57:00+00')
),
pending_reservations AS (
	SELECT
	*,
	ROW_NUMBER() OVER (ORDER BY reservation_id) AS n
	FROM joined_reservation_and_payment_mothod
	WHERE reservation_status = 'Pending'
	ORDER BY reservation_id		--Changing the order would affect how the syntetic records would be joined
),
-- For pending reservations only Payment statuses allowed should be Failed or Pending
synthetic_pending_payments (
    n,
    attempt_number,
    payment_status,
    failure_code,
    attempted_at
) AS (
    VALUES
        -- Initial payment attempts
        (1, 1, 'Pending', NULL,        TIMESTAMPTZ '2026-12-15 10:15:00+00'),
        (2, 1, 'Failed',  'INS_FUNDS', '2026-12-15 11:20:00+00'),
        (3, 1, 'Pending', NULL,        '2026-12-15 12:30:00+00'),
        (4, 1, 'Failed',  'DECLINED',  '2026-12-15 09:45:00+00'),
        (5, 1, 'Pending', NULL,        '2026-12-15 13:10:00+00'),
        (6, 1, 'Pending', NULL,        '2026-12-15 14:25:00+00'),
        (7, 1, 'Failed',  'TIMEOUT',   '2026-12-15 10:50:00+00'),
        (8, 1, 'Pending', NULL,        '2026-12-15 15:30:00+00'),
        (9, 1, 'Failed',  'INS_FUNDS', '2026-12-15 11:15:00+00'),

        -- Pending retries after failed attempts
        (2, 2, 'Pending', NULL, '2026-12-15 11:35:00+00'),
        (4, 2, 'Pending', NULL, '2026-12-15 10:00:00+00')
),
payments_for_Completed_Confirmed_or_Cancelled_reservations AS (
	SELECT
		*
	FROM completed_confirmed_or_cancelled_reservations r
	JOIN synthetic_successful_payments s ON r.n = s.n
),
payments_for_pending_reservations AS (
	SELECT
		*
	FROM pending_reservations r
	JOIN synthetic_pending_payments s ON r.n = s.n
)
INSERT INTO payment (
	payment_method_id,
	payment_status,
	reservation_id,
	amount,
	currency,
	attempted_at,
	failure_code
) 
SELECT
	payment_method_id,
	payment_status,
	reservation_id,
	total AS amount,
	currency,
	attempted_at,
	failure_code
FROM payments_for_Completed_Confirmed_or_Cancelled_reservations
UNION ALL     --Union both data sets to be inserted
SELECT
	payment_method_id,
	payment_status,
	reservation_id,
	total AS amount,
	currency,
	attempted_at,
	failure_code
FROM payments_for_pending_reservations;