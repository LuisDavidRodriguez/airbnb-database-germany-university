-- I need to create a parameterized function,
-- this should accept the:
-- accommodation_id, check_in and check_out date
-- it must retrieve the accommodation rates
-- and calculate internally how many nights and the rates applicable to each night
-- we can re-use the logic we added for populating the JSON detailed_price_items in the seed\019_2_reservation_totals_json.sql,
-- where we are creating sequences of nights between check_in and check_out
-- Finally this function must return, the expected aernings and commissions

-- The calculator function estimates potential host income assuming full occupancy during the selected period, excluding cleaning fees and other operating expenses.
-- It is a Frankenstein! It combines a lot of the techniques I have lernt plus more! and works :D

-- https://www.postgresql.org/docs/current/sql-createfunction.html
CREATE TYPE calculated_expected_host_income AS (
	nights int,
	nights_in_special_rate int,
	nights_in_weekend_rate int,
	nights_in_standard_rate int,
	gross_accommodation_income NUMERIC(12, 2),
	platform_commission NUMERIC(12, 2),
	expected_net_income NUMERIC(12, 2),
	detailed_price_item JSON
);

CREATE FUNCTION calculate_expected_host_income(
	p_accommodation_id BIGINT,
	p_start_date DATE,
	p_end_date DATE) RETURNS calculated_expected_host_income
    AS $$ 
    	DECLARE
    		result calculated_expected_host_income;
    		accommodation_exists BOOLEAN;
      BEGIN

        -- EARLY RETURNS VALIDATION LOGIC
        IF p_start_date IS NULL
          OR p_end_date IS NULL
          OR p_start_date >= p_end_date THEN
            RAISE EXCEPTION 'A valid date range is required';
        END IF;
          
        SELECT EXISTS ( -- THE USE OF EXIST IS STRATEGIC exist stops searching as soon as one record is found
          SELECT 1
          FROM accommodation a
          JOIN rate r ON r.accommodation_id = a.accommodation_id
          WHERE a.accommodation_id = p_accommodation_id
        ) INTO accommodation_exists;
          
        IF accommodation_exists = FALSE THEN
          RAISE EXCEPTION 'Accommodation does not exist or does not have Rates defined';
        END IF;
        -- END OF EARLY RETURNS

        -- Adapted logic from seed/reservation_totals_json.sql
        -- maybe we could crate a view to get the nights and rating per night
        WITH queried_accommodation_rate AS (
          SELECT *
          FROM rate r
          WHERE r.accommodation_id = p_accommodation_id
        ),
        get_nights_per_date_range AS (
          SELECT
            p_accommodation_id AS accommodation_id,
            night::date AS stay_date,
            EXTRACT(ISODOW FROM night) AS day_of_week -- To know if the day is {1, 2, ... 7} and determine whether weekend or not
          FROM generate_series(					-- Create a series of records from start_date to end_date, one day per record
              p_start_date::timestamp,
              p_end_date::timestamp - INTERVAL '1 day',
              INTERVAL '1 day'
            ) AS nights(night)
		    ),
        -- Adapted from seed/reservation_total_json.sql
		    get_rate_type_per_night_reservation AS (
		      SELECT
		        nights.accommodation_id,
		        nights.stay_date,
		        nights.day_of_week,
		        selected_rate.rate_id,
		        selected_rate.rate_type,
		        selected_rate.price		
		      FROM get_nights_per_date_range nights		
		      CROSS JOIN LATERAL (
		        SELECT
		            qar.rate_id,
		            qar.rate_type,
		            qar.price		
		        FROM queried_accommodation_rate qar
		
		        WHERE (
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
        -- Using filter I can use the aggregation as if I were grouping by! but it returns a column instead of a record
        -- useful to produce my final return type.
        nights_per_rate AS (
            SELECT
              p_accommodation_id AS accommodation_id,
              COUNT(*) AS nights,
                COUNT(*) FILTER (WHERE rate_type = 'Special') AS special_nights,
                COUNT(*) FILTER (WHERE rate_type = 'Weekend') AS weekend_nights,
                COUNT(*) FILTER (WHERE rate_type = 'Standard') AS standard_nights
            FROM get_rate_type_per_night_reservation
        ),
        -- Adapted from seed/reservation_total_json.sql
        -- Now that we have the nightly items with reservation_id we need to build the JSON
        -- We want to create this object per record to match or Entity Relationship model
        -- {"date": "2026-12-24", "rate_type": "Standar", "Amount": "100.00"}
        get_nightly_price_items AS (
          SELECT
            price,
            JSON_BUILD_OBJECT(
              'date', stay_date,
              'rate_type', rate_type,
              'amount', price::TEXT
            ) AS price_item
          FROM get_rate_type_per_night_reservation
        ),
        -- Adapted from seed/reservation_total_json.sql
        -- We need to agregate every price_item into an array
        -- To achieve "nights": [{"date": "2026-12-24", "rate_type": "Standar", "Amount": "100.00"}, {"date": "2026-12-24", "rate_type": "Standar", "Amount": "100.00"}]
        aggregated_reservation_pricing AS (
          SELECT
            p_accommodation_id AS accommodation_id,
            SUM(price) AS subtotal,
            JSON_AGG(
              price_item ORDER BY price_item->>'date'	-- this syntax extract from the price_item object the field date! it is a JSON field extraction
            ) AS nights
          FROM get_nightly_price_items
        )

        -- Produce the final result shape
        -- this was the only way I found in theory the JOIN is only Joining one record
        -- per CTE, but I joined it using accommodation_id which at the end refers to p_accommodation_id
        SELECT
        	n.nights,
        	n.special_nights,
        	n.weekend_nights,
        	n.standard_nights,
        	COALESCE(p.subtotal, 0) AS gross_accommodation_income,
        	COALESCE(ROUND(p.subtotal * 0.03, 2), 0) AS platform_commission,
        	COALESCE(p.subtotal - ROUND(p.subtotal * 0.03, 2), 0) AS expected_net_income,
        	p.nights AS detailed_price_item
        FROM nights_per_rate n
        JOIN aggregated_reservation_pricing p ON n.accommodation_id = p.accommodation_id
        INTO result;
        

		    RETURN result;

      
      END;
$$ LANGUAGE plpgsql;

-- SELECT * FROM calculate_expected_host_income(6, '2027-09-26', '2027-10-02'); -- Invocation!
-- Or use named arguments
-- SELECT * FROM calculate_expected_host_income(p_accommodation_id => 6, p_start_date => '2027-12-26', p_end_date => '2027-10-02');