# Airbnb Database User Manual

## Installation and replication
1. Clone the repository and follow the [MANUAL_INSTRUCTIONS](installation/MANUAL_INSTRUCTIONS.md) to create and populate the database.


## Connecting to the database
After successfully installing the database, you can connect to it using DBeaver, a graphical database management tool.

- (If you haven't yet) Configure the connection using the host, port, database name, username, and password for your PostgreSQL installation.
![alt text](docs/images/user-manual/image-5.png)

- Once connected to the database and the schema and seed data have been loaded, you can execute queries.
Select the database and open **SQL Editor → New SQL Script**.
<br>


![alt text](docs/images/user-manual/image-3.png)

## Example queries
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
![alt text](docs/images/user-manual/image.png)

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
![alt text](docs/images/user-manual/image-6.png)

<br>

The host income calculator estimates potential income assuming full occupancy during the selected date range (start date inclusive, end date exclusive). It applies the corresponding nightly rates and deducts the 3% platform commission. Cleaning fees and other operating expenses are excluded.

```SQL
-- Provide the accommodation ID, start date, and end date to calculate expected host income.
SELECT * FROM calculate_expected_host_income(p_accommodation_id => 6, p_start_date => '2027-09-26', p_end_date => '2027-10-03');

-- Explore the accommodation's different rates and adjust the date arguments to obtain different results.
-- SELECT * FROM rate WHERE accommodation_id = 6
```
![alt text](docs/images/user-manual/image-9.png)
Example of the `detailed_price_item` JSON array produced by the calculator:

```json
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
![alt text](docs/images/user-manual/image-7.png)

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
![alt text](docs/images/user-manual/image-8.png)
> Social Connection is based on Directed Graph Theory
![alt text](docs/images/user-manual/image-10.png)
This view retrieves reviews written by the direct social connections of a specified application user, eliminating duplicate connections across social media providers.

```SQL
-- Retrieve reviews written by direct social contacts of application user 8.
  SELECT *
  FROM vw_view_social_network_reviews
  WHERE initiating_connection_user_id = 8;
```
![alt text](docs/images/user-manual/image-11.png)

<br>

``` SQL
-- Queries to get the metadata requested.

-- Number of tables.
SELECT COUNT(*) AS total_tables
FROM information_schema.tables
WHERE table_schema = 'public'
AND table_type = 'BASE TABLE';

-- Number of entries per table
SELECT
    relname AS table_name,
    n_live_tup AS estimated_entries
FROM pg_stat_user_tables
ORDER BY relname;

-- Total database size.
SELECT
    current_database() AS database_name,
    pg_size_pretty(
        pg_database_size(current_database())
    ) AS database_size;

-- Individual table sizes.
SELECT
    relname AS table_name,
    pg_size_pretty(
        pg_total_relation_size(relid)
    ) AS total_size
FROM pg_stat_user_tables
ORDER BY pg_total_relation_size(relid) DESC;
```
![alt text](docs/images/user-manual/image-12.png)


### Further exploration
Use the Entity Relationship Model (ERM) below to explore the relationships between entities. The repository also includes the schema, seed data, and test scripts for further exploration.
### ERM:
![alt text](docs/images/user-manual/image-1.png)

