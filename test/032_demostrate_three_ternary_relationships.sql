-- Get the full accommodation address data accommodation_address,   address, accommodation
SELECT
    a.accommodation_id,
    acc.name,
    acc.description,
    a.address_id,
    a.latitude,
    a.longitude,
    a.address_references,
    b.street,
    b.neighborhood,
    b.city,
    b.country
FROM accommodation_address a
JOIN address b ON a.address_id = b.address_id
JOIN accommodation acc ON a.accommodation_id = acc.accommodation_id;

-- Get full user address, user_address -> address -> app_user -> phone 
SELECT
	u."name" || ' ' || u.last_name AS full_name,
	u.email,
	phone.phone_number,
	ua.address_id,
	ua.alias,
	ua.address_notes,
	a.street,
	a.neighborhood,
	a.country
FROM user_address ua
JOIN address a ON ua.address_id = a.address_id
JOIN app_user u ON ua.app_user_id = u.app_user_id
JOIN phone ON u.app_user_id = phone.app_user_id;


--Get the full trace of a review , review -> app_user(get author_name) -> reservation -> app_user (get guest name) -> accommodation -> app_user (get host name)
SELECT 
	r.review_id,
	r.author_user_id,
	author.name AS author_name,
	r."comments",
	r.review_type,
	r.stars_count,
	res.reservation_id,
	res.check_in,
	res.check_out,
	guest."name" AS guest_name,
	host."name" AS host_name,
	acc.accommodation_id,
	acc."name" AS accommodation_name
FROM review r
JOIN app_user author ON r.author_user_id = author.app_user_id
JOIN reservation res ON r.reservation_id = res.reservation_id
JOIN app_user guest ON res.guest_id = guest.app_user_id
JOIN accommodation acc ON res.accommodation_id = acc.accommodation_id
JOIN app_user host ON acc.app_user_id = host.app_user_id;


-- Get user connection to users, app_user -> socia_account -> social-connection -> social_account -> app_user 
SELECT 
a.name || ' ' || a.last_name AS fullname,
b.social_account_id,
b.provider,
c.connected_account_id,
connected_account.app_user_id AS connected_app_user_id,
connected_user."name" || ' ' || connected_user.last_name AS connected_app_user_fullname
FROM app_user a
JOIN social_account b ON a.app_user_id = b.app_user_id
JOIN social_connection c ON b.social_account_id = c.social_account_id
JOIN social_account connected_account ON c.connected_account_id = connected_account.social_account_id
JOIN app_user connected_user ON connected_account.app_user_id = connected_user.app_user_id;


