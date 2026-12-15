-- I'm gonna take it easy in this seeding haha I'm tired, I wasn't expecting this project to take me that long, but I'm learning a lot!
-- Ok for a review I need to get the reservation_ID but a reservation must be Completed
-- We cannot take any user simply as the author_user_id of the review, we have to take users which participate in the reservation
-- to get the guest we can derivate it going to reservation -> guest_id
-- to get the host go have to go deeper in the relationship reservation -> accommodation -> app_user_id
-- Remember that the host can review the guest
-- Whilts the guest can review both Host and Accommodation

-- I'll create some synthetic reviews, without using specific ids, what I can think of is creating a CTE
-- which Joining reservation and accommodation and return simply reservation_id, guest_id, host_id
-- Then using ROW_NUMBER from that joined relationship will join the synthetic reviews

WITH completed_reservations_data AS (
  SELECT
    reservation_id,
    guest_id,
    accommodation_id
  FROM reservation
  WHERE reservation_status = 'Completed'
),
completed_reservations_with_hosts AS (
	SELECT 
		r.reservation_id,
		r.guest_id,
		app_user_id AS host_id,
		r.accommodation_id,
		ROW_NUMBER() OVER (ORDER BY reservation_id) AS n
	FROM accommodation a
	JOIN completed_reservations_data r ON r.accommodation_id = a.accommodation_id 
),
-- After running completed_reservations_data we have 20 completed reservations I'm going to create more than 20 reviews
-- to simulate they were created from host to guest, or to guest to host, or to guest to accommodation
synthetic_reviews (
    n,
    review_type,
    stars_count,
    comments
) AS (
    VALUES
        -- Guest reviews the accommodation
        (1, 'Accommodation', 5.0, 'Beautiful property with excellent amenities.'),
        (2, 'Accommodation', 4.5, 'Very comfortable stay with a wonderful view.'),
        (3, 'Accommodation', 5.0, 'Clean, spacious and exactly as described.'),
        (4, 'Accommodation', 3.5, 'Nice accommodation but the internet was unreliable.'),
        (5, 'Accommodation', 4.0, 'Well equipped and conveniently located.'),
        (6, 'Accommodation', 5.0, 'Excellent facilities and comfortable beds.'),
        (7, 'Accommodation', 4.5, 'Wonderful location and peaceful surroundings.'),
        (8, 'Accommodation', 3.0, 'The property could benefit from better maintenance.'),
        (9, 'Accommodation', 4.0, 'Comfortable apartment with everything we needed.'),
        (10, 'Accommodation', 5.0, 'Fantastic experience. Would definitely return.'),
        (11, 'Accommodation', 4.5, 'Beautiful interior and excellent cleanliness.'),
        (12, 'Accommodation', 4.0, 'Good accommodation within walking distance of attractions.'),
        (13, 'Accommodation', 5.0, 'Exceeded our expectations in every respect.'),
        (14, 'Accommodation', 2.5, 'Several amenities were not functioning properly.'),
        (15, 'Accommodation', 4.5, 'Modern apartment with a fully equipped kitchen.'),
        (16, 'Accommodation', 5.0, 'Perfect accommodation for a relaxing vacation.'),
        (17, 'Accommodation', 4.0, 'Pleasant stay, although the bedroom was slightly noisy.'),
        (18, 'Accommodation', 3.5, 'Good location but cleanliness could be improved.'),
        (19, 'Accommodation', 5.0, 'Exceptional property with outstanding facilities.'),
        (20, 'Accommodation', 4.5, 'Very enjoyable stay and comfortable surroundings.'),

        -- Guest reviews the host
        (1, 'Host', 5.0, 'Very responsive and helpful throughout our stay.'),
        (3, 'Host', 4.5, 'Friendly host with clear check-in instructions.'),
        (5, 'Host', 5.0, 'Excellent communication and hospitality.'),
        (7, 'Host', 4.0, 'Helpful host who answered all our questions.'),
        (9, 'Host', 3.0, 'Communication was occasionally slow.'),
        (11, 'Host', 5.0, 'The host made us feel very welcome.'),
        (13, 'Host', 4.5, 'Professional and accommodating host.'),
        (15, 'Host', 5.0, 'Flexible check-in and excellent communication.'),
        (17, 'Host', 3.5, 'Friendly but difficult to contact at times.'),
        (19, 'Host', 4.5, 'Very attentive and provided useful local recommendations.'),

        -- Host reviews the guest
        (2, 'Guest', 5.0, 'Respectful guest who left the property spotless.'),
        (4, 'Guest', 4.5, 'Good communication and respected the house rules.'),
        (6, 'Guest', 5.0, 'Excellent guest. Would gladly host again.'),
        (8, 'Guest', 3.0, 'The property required additional cleaning after checkout.'),
        (10, 'Guest', 4.5, 'Polite and responsible guest.'),
        (12, 'Guest', 5.0, 'Excellent communication and punctual checkout.'),
        (14, 'Guest', 2.0, 'Several house rules were not respected.'),
        (16, 'Guest', 5.0, 'Wonderful guest who took great care of the property.'),
        (18, 'Guest', 4.0, 'Pleasant guest with no significant issues.'),
        (20, 'Guest', 4.5, 'Respectful and easy to communicate with.')
),
-- The challenge here is to use the reservation_type, If it is Accommodation then the author_id must be that of a guest_id
-- If the type is Host then the author_id must be that of a guest_id
-- Finally if the type is Guest then the author_id must be that of a Host.
-- The reservation type descripves who or what is being reviewed, not who wrote the review.
joined_synthetic_reviews_with_reservations AS (
	SELECT
		r.reservation_id,
		CASE 
			WHEN s.review_type = 'Host'
				THEN r.guest_id
			WHEN s.review_type = 'Accommodation'
				THEN r.guest_id
			ELSE r.host_id
		END AS author_user_id,
		s.comments,
		s.review_type,
		s.stars_count
	FROM completed_reservations_with_hosts r
	JOIN synthetic_reviews s ON s.n = r.n 
)

INSERT INTO review (
	reservation_id,
	author_user_id,
	comments,
	review_type,
	stars_count
)
SELECT
	reservation_id,
	author_user_id,
	comments,
	review_type,
	stars_count
FROM joined_synthetic_reviews_with_reservations;
