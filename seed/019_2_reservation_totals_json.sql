-- Now that we have the reservations seeded and with unique ID
-- We will consacrate this seed file to create the JSON and calculate totals using the Rates!
-- This was really complicated and required a lot of help and time, but the amazing of all this pipeline is that
-- we are using dynamic data, we are not just creating and inserting a series of Values but we are taking the dynamic data
-- of the data base, and building the JSON snapshot, extracting the nights comprised in a Data Range check_in check_out
-- Consulting each rate_type according to the dates whether is weekend or Special rate, extracting the price per night and finally Building the JSON Snapshot
-- All within the database engine. If the data changes these snapshots will change too. 
WITH queried_accommodation_rate AS (
	SELECT
		a.accommodation_id,
		r.price,
		r.rate_type,
		r.valid_from,
		r.valid_to,
		r.rate_id
	FROM rate r
	JOIN accommodation a ON a.accommodation_id = r.accommodation_id 
),
-- How many nights per reservation, we want also to get the day of the week to discern between weekend reservation = {1, 2... 7}.
-- Then for each reservation, we use the check_in and check_out to generate a series, that means for each interval we get a number of records
-- matching the nights between the check_in and check_out. This will help us to know which rate should appy for each night
get_nights_per_reservation AS (
	SELECT
		accommodation_id,
		guest_id,
		reservation_id,
		night::date AS stay_date,
		EXTRACT(ISODOW FROM night) AS day_of_week
	FROM reservation res
	CROSS JOIN LATERAL generate_series(					-- Use the check_in and check_out to create a series with 1 day as interval
		res.check_in::timestamp,
		res.check_out::timestamp - INTERVAL '1 day',
		INTERVAL '1 day'
	) AS nights(night)
),
-- We have to get from the reservation which is special
-- Which is weekend, and lastly standard
-- With the Case statements we can asign and honor the hierarchy of Standar > Weekend > Standar
-- If a date is Special but also weekend then Special is used
-- OK this part was really difficult :/
get_rate_type_per_night_reservation AS (
    SELECT
        nights.reservation_id,
        nights.accommodation_id,
        nights.guest_id,
        nights.stay_date,
        nights.day_of_week,
        selected_rate.rate_id,
        selected_rate.rate_type,
        selected_rate.price

    FROM get_nights_per_reservation nights

    CROSS JOIN LATERAL (
        SELECT
            qar.rate_id,
            qar.rate_type,
            qar.price

        FROM queried_accommodation_rate qar

        WHERE qar.accommodation_id = nights.accommodation_id
          AND (
                -- Special: Only during its validity period
                (
                    qar.rate_type = 'Special'
                    AND nights.stay_date >= qar.valid_from
                    AND nights.stay_date < qar.valid_to
                )

                OR

                -- Weekend: Only on Saturday or Sunday
                (
                    qar.rate_type = 'Weekend'
                    AND nights.day_of_week IN (6, 7)
                )

                OR

                -- Standard: Always available as fallback
                qar.rate_type = 'Standard'
          )

        ORDER BY
            CASE qar.rate_type
                WHEN 'Special' THEN 1
                WHEN 'Weekend' THEN 2
                WHEN 'Standard' THEN 3
            END

        LIMIT 1

    ) selected_rate
),
-- Now that we have the nightly items with reservation_id we need to build the JSON
-- We want to create this object per record to match or Entity Relationship model
-- {"date": "2026-12-24", "rate_type": "Standar", "Amount": "100.00"}
get_nightly_price_items AS (
	SELECT
		reservation_id,
		price,
		JSON_BUILD_OBJECT(
			'date', stay_date,
			'rate_type', rate_type,
			'amount', price::TEXT
		) AS price_item
	FROM get_rate_type_per_night_reservation
),
-- We need to agregate every price_item into an array
-- To achieve "nights": [{"date": "2026-12-24", "rate_type": "Standar", "Amount": "100.00"}, {"date": "2026-12-24", "rate_type": "Standar", "Amount": "100.00"}]
aggregated_reservation_pricing AS (
	SELECT
		reservation_id,
		SUM(price) AS subtotal,
		JSON_AGG(
			price_item ORDER BY price_item->>'date'	-- this syntax extract from the price_item object the field date! it is a JSON field extraction
		) AS nights
	FROM get_nightly_price_items
	GROUP BY reservation_id
),
-- Build the whole JSON object
-- {"currency": "EUR", "nights": [price_item, price_item], fees: ["type": "Cleaning", "amount": "35.00"]}
final_reservation_pricing AS (
	SELECT
		reservation_id,
		subtotal + 35.00 AS total,
		JSON_BUILD_OBJECT(
			'currency', 'EUR',
			'nights', nights,
			'fees', JSONB_BUILD_ARRAY(
				JSON_BUILD_OBJECT(
					'type', 'Cleaning',
					'amount', '35.00'
				) 
			)
		) AS detailed_price_items
	FROM aggregated_reservation_pricing
)
-- Insert finally the JSON and aggregated data!!
UPDATE reservation res
SET
	total = pricing.total,
	detailed_price_items = pricing.detailed_price_items
FROM final_reservation_pricing pricing
WHERE res.reservation_id = pricing.reservation_id;

-- RETURNING res.*;
-- Commented to not flood the PowerShell when running this with the long JSONS