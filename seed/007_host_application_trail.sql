WITH host_application_records AS (
	SELECT
		host_application_id,
		application_date,
		ROW_NUMBER() OVER (ORDER BY host_application_id) AS n		-- This column will be used to JOIN the host application with a realion of mocked trails, even if the host_application_id are not continous this n column will start always from 1 and sequentially
	FROM host_application
	ORDER BY host_application_id
),
-- I generated some events, the inportantfact is that n will be joined with host_application_records, therefore the n=1 will have 3 events, application n=2 will have 1... 
mocked_trail_values(
	n,
	event_order,
	application_event,
	authorization_event
) AS (
	VALUES
		-- Application n=1: 3 events
        (1, 1, 'Submitted', NULL),
        (1, 2, 'UnderReview', NULL),
        (1, 3, NULL, 'Approved'),

        -- Application n=2: 1 event
        (2, 1, 'Submitted', NULL),

        -- Application n=3: 4 events
        (3, 1, 'Submitted', NULL),
        (3, 2, 'UnderReview', NULL),
        (3, 3, 'MoreDocumentsRequired', NULL),
        (3, 4, 'UnderReview', NULL),

        -- Application n=4: 2 events
        (4, 1, 'Submitted', NULL),
        (4, 2, 'UnderReview', NULL),

        -- Application 5: 3 events
        (5, 1, 'Submitted', NULL),
        (5, 2, 'UnderReview', NULL),
        (5, 3, NULL, 'Approved'),

        -- Application 6: 1 event
        (6, 1, 'Submitted', NULL),

        -- Application 7: 3 events
        (7, 1, 'Submitted', NULL),
        (7, 2, 'UnderReview', NULL),
        (7, 3, NULL, 'Approved'),

        -- Application 8: 2 events
        (8, 1, 'Submitted', NULL),
        (8, 2, 'UnderReview', NULL),

        -- Application 9: 1 event
        (9, 1, 'Submitted', NULL),

        -- Application 10: 2 events
        (10, 1, 'Submitted', NULL),
        (10, 2, 'UnderReview', NULL),

        -- Application 11: 3 events
        (11, 1, 'Submitted', NULL),
        (11, 2, 'UnderReview', NULL),
        (11, 3, NULL, 'Approved'),

        -- Application 12: 2 events
        (12, 1, 'Submitted', NULL),
        (12, 2, 'UnderReview', NULL),

        -- Application 13: 1 event
        (13, 1, 'Submitted', NULL),

        -- Application 14: 2 events
        (14, 1, 'Submitted', NULL),
        (14, 2, 'MoreDocumentsRequired', NULL),

        -- Application 15: 1 event
        (15, 1, 'Submitted', NULL),

        -- Application 16: 2 events
        (16, 1, 'Submitted', NULL),
        (16, 2, 'UnderReview', NULL),

        -- Application 17: 2 events
        (17, 1, 'Submitted', NULL),
        (17, 2, 'UnderReview', NULL),

        -- Application 18: 2 events
        (18, 1, 'Submitted', NULL),
        (18, 2, 'UnderReview', NULL),

        -- Application 19: 1 event
        (19, 1, 'Submitted', NULL),

        -- Application 20: 2 events
        (20, 1, 'Submitted', NULL),
        (20, 2, 'UnderReview', NULL)
),
-- Since the data base would be inserting all records virtually at the same time, the ocurred at would mark the occurred_at at the same time for all records, I'd like to have some more real date values
generated_ocurred_at_intervals AS (
	SELECT
		ha.host_application_id,
		mt.event_order,
		mt.application_event,
		mt.authorization_event,
		(
			ha.application_date + TIME '08:30'
			+ (mt.event_order - 1) * INTERVAL '45 minutes'
		)AT TIME ZONE 'America/Mexico_City' AS occurred_at -- we use the host_application.application_date and build a time of 08:30, using each event_order (1, 2, 3...) build an interval of 45 minutes, therefore if event_order is 1 - 1 * 45 = 0 minutes, if 2 - 1 * 45 = 45 minutes, which would be sumed to 8:30 therefore for event order 1 the time would be 8:30, for event order 2 9:15 ...
	FROM host_application_records ha
	JOIN mocked_trail_values mt ON ha.n = mt.n
	ORDER BY ha.host_application_id, mt.event_order
)
-- Finally insert to host_application_trail the generated data.
INSERT INTO host_application_trail (
	occurred_at,
	application_event,
	authorization_event,
	host_application_id
)
SELECT
	occurred_at,
	application_event,
	authorization_event,
	host_application_id
FROM generated_ocurred_at_intervals;

-- Validate insertion
-- Commented to not flood the PowerShell when running this seeding with the photos bytes
-- SELECT
-- 	host_application_trail_id ,
-- 	occurred_at,
-- 	host_application_id,
-- 	application_event,
-- 	authorization_event
-- FROM host_application_trail
-- ORDER BY host_application_trail_id;