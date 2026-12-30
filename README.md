# Airbnb Database User Manual

## Installation and replication
1. Clone the repository and follow the [Installation Instructions](installation/MANUAL_INSTRUCTIONS.md) to create and populate the database.


## Connecting to the database
After successful DataBase migration we can play with it :D.
Through this demonstration I'll use DBeaver as my graphical tool for connecting and querying the dataBase

- Configure your connection to the database, provide the ports, user and password of your own configuration
![alt text](image-5.png)

- Now that the database is visible, all schemas and data are loaded we can run some queries.
Select the DataBase and -> SQLEditor -> New SQL Script
<br>
![alt text](image-3.png)

## Now the fun Part! run some queries!!
```SQL
-- Let's get to know our users! Get full user address, user_address -> address -> app_user -> phone 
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
```
![alt text](image.png)

<br>

```SQL
-- Get the full accommodation address data Joining accommodation_address ->  address -> accommodation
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
```
![alt text](image-6.png)

<br>

```SQL
-- You can even forecast the income a host would get from an accommodation! with our host income calculator, you only need to provide the arguments
-- p_accommodation_id, p_start_date and p_end_date. The system then will join and produce a result with the details
SELECT * FROM calculate_expected_host_income(p_accommodation_id => 6, p_start_date => '2027-09-26', p_end_date => '2027-10-03');

-- With this select you can explore the different rates and accommodation has, and adjust your arguments to get different results
-- SELECT * FROM rate WHERE accommodation_id = 6
```
![alt text](image-9.png)
```JSON
// Example of the detailed_price_items produced by the calculator!
detailed_price_item:
  [
    {"date" : "2027-09-26", "rate_type" : "Weekend", "amount" : "230.00"},
    {"date" : "2027-09-27", "rate_type" : "Standard", "amount" : "190.00"},
    {"date" : "2027-09-28", "rate_type" : "Standard", "amount" : "190.00"},
    {"date" : "2027-09-29", "rate_type" : "Standard", "amount" : "190.00"},
    {"date" : "2027-09-30", "rate_type" : "Standard", "amount" : "190.00"},
    {"date" : "2027-10-01", "rate_type" : "Special", "amount" : "280.00"},
    {"date" : "2027-10-02", "rate_type" : "Special", "amount" : "280.00"}
  ] 
```

<br>

```SQL
-- Do you want to know which reviews exist on the system?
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
```
![alt text](image-7.png)

<br>

```SQL
-- Or get to know their Social media connections with this powerful query! you can use the social_account connections to relate users and get to know the activity of their contacts
-- Get user connection to users, app_user -> social_account -> social-connection -> social_account -> app_user 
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
JOIN app_user connected_user ON connected_account.app_user_id = connected_user.app_user_id
ORDER BY fullname;
```
![alt text](image-8.png)
> Social Connection is based on Directed Graph Theory
![alt text](image-10.png)
```SQL
-- Demonstration! of social_account activity :D Just consume the view with the current app_user logged in
-- and should return the reviews made by those users connected through social_accounts with your user logged in
  SELECT *
  FROM vw_view_social_network_reviews
  WHERE initiating_connection_user_id = 8;
```
![alt text](image-11.png)


### You can do much more it is a fully functional Database
I'll leave to you the ERM to explore the relationships between entities. Please explore the project, schemas, seeding files ald test files! it was a lot of work.
### ERM:
![alt text](image-1.png)

