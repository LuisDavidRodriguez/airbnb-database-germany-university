-- This data represents a challenge
-- Identify users which have a host_application record, which is Authorized by a record in host_application_trial
-- Not all users were authorized.
-- We also need to populate some recursive acommodations, I'm going to add those accommodations later

WITH users_with_host_authorized AS (
  SELECT
    u.app_user_id,
    h.host_application_id,
    t.host_application_trail_id,
    t.occurred_at,
    t.application_event,
    t.authorization_event,
    ROW_NUMBER() OVER (ORDER BY u.app_user_id) AS n
  FROM app_user u
  JOIN host_application h ON u.app_user_id = h.app_user_id
  JOIN host_application_trail t ON h.host_application_id = t.host_application_id -- Potential one-to-many join expansion, app_user_id X host_application_trial
  WHERE t.authorization_event = 'Approved'
),
-- With our data we only have 4 users with Approved host application, we need to create 5 accommodation for each user to get 20 records
synthetic_accommodations (
    host_n,		-- used to join with n in users_with_host_authorized. Again we cannot use app_user_id because that id cannot be sequential.
    accommodation_n,
    name,
    description,
    size_square_meters,
    rooms_count,
    beds_count,
    bathroom_count,
    floor,
    accommodation_status
) AS (
    VALUES
        -- Host 1: Accommodations 1–5
        (1, 1, 'Lakeside Cabin', 'Cozy wooden cabin near the lake in Valle de Bravo.', 85.50, 2, 3, 1, 0, 'Published'),
        (1, 2, 'Avandaro Forest Retreat', 'Quiet mountain house surrounded by pine trees.', 145.00, 3, 4, 2, 0, 'Published'),
        (1, 3, 'Colonial Garden House', 'Traditional Mexican house with a private courtyard.', 180.00, 3, 5, 2, 0, 'Published'),
        (1, 4, 'Ocean View Apartment', 'Modern apartment near the beach with ocean views.', 75.00, 2, 2, 1, 3, 'Published'),
        (1, 5, 'Caribbean Family Villa', 'Spacious villa with a private pool and garden.', 240.00, 4, 6, 3, 0, 'Draft'),

        -- Host 2: Accommodations 6–10
        (2, 6, 'Merida Historic Home', 'Restored historic home with a central courtyard.', 160.00, 3, 4, 2, 0, 'Published'),
        (2, 7, 'Paris Marais Studio', 'Compact studio in the historic Marais district.', 32.50, 1, 1, 1, 2, 'Published'),
        (2, 8, 'Lyon Riverside Loft', 'Bright loft near the Rhone river and city center.', 68.00, 1, 2, 1, 4, 'Published'),
        (2, 9, 'Marseille Port Apartment', 'Comfortable apartment close to the old port.', 92.00, 2, 3, 1, 2, 'Published'),
        (2, 10, 'Alsace Wine Route Cottage', 'Traditional Alsatian cottage near local vineyards.', 110.00, 2, 3, 1, 0, 'Inactive'),

        -- Host 3: Accommodations 11–15
        (3, 11, 'Berlin Urban Loft', 'Contemporary loft in the Kreuzberg neighborhood.', 78.00, 2, 2, 1, 3, 'Published'),
        (3, 12, 'Heidelberg Old Town Flat', 'Charming apartment near the historic university.', 64.00, 2, 3, 1, 1, 'Published'),
        (3, 13, 'Munich City Apartment', 'Modern apartment with convenient public transport.', 105.00, 3, 4, 2, 5, 'Published'),
        (3, 14, 'Hamburg Harbor Residence', 'Spacious residence overlooking the harbor.', 135.00, 3, 4, 2, 6, 'Published'),
        (3, 15, 'Barcelona Modernist Flat', 'Elegant apartment near the Eixample district.', 88.50, 2, 3, 1, 2, 'Draft'),

        -- Host 4: Accommodations 16–20
        (4, 16, 'Madrid Central Studio', 'Convenient studio within walking distance of major attractions.', 38.00, 1, 1, 1, 3, 'Published'),
        (4, 17, 'Florence Renaissance Apartment', 'Historic apartment near the city center.', 72.00, 2, 2, 1, 2, 'Published'),
        (4, 18, 'Rome Trastevere Retreat', 'Cozy apartment in a lively traditional neighborhood.', 58.00, 1, 2, 1, 1, 'Published'),
        (4, 19, 'Denver Mountain View Home', 'Comfortable home with beautiful mountain views.', 195.00, 3, 5, 2, 0, 'Published'),
        (4, 20, 'Miami Beach Getaway', 'Sunny apartment a short walk from the beach.', 98.00, 2, 3, 2, 7, 'Inactive')
)
INSERT INTO accommodation (
    app_user_id,
    name,
    description,
    size_square_meters,
    rooms_count,
    beds_count,
    bathroom_count,
    floor,
    accommodation_status
)
SELECT
    u.app_user_id,
    a.name,
    a.description,
    a.size_square_meters,
    a.rooms_count,
    a.beds_count,
    a.bathroom_count,
    a.floor,
    a.accommodation_status
FROM users_with_host_authorized u
JOIN synthetic_accommodations a ON u.n = a.host_n
ORDER BY u.app_user_id;

-- VALIDATE ACCOMMODATION INSERTION
-- SELECT * FROM accommodation ORDER BY app_user_id;
-- Commented to not flood the PowerShell console