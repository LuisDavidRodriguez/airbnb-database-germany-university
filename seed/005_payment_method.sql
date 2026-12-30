WITH twenty_aliases(alias, n) AS (    --I created these 20 aliases to resemble credible aliases, they will be joined using the n column
	VALUES
		('Personal Card', 1),
        ('Travel Card', 2),
        ('Online Shopping', 3),
        ('Emergency Card', 4),
        ('Business Expenses', 5),
        ('Daily Purchases', 6),
        ('Family Expenses', 7),
        ('Vacation Card', 8),
        ('Primary Visa', 9),
        ('Backup Card', 10),
        ('Monthly Bills', 11),
        ('Subscriptions', 12),
        ('Weekend Spending', 13),
        ('Work Travel', 14),
        ('Household Card', 15),
        ('International Card', 16),
        ('Groceries', 17),
        ('Personal Savings', 18),
        ('Entertainment', 19),
        ('Everyday Card', 20)
),
numbered_users AS (   --This CTE is needed to create the n column and do not join with aliases using the app_user_id, since in real world scenarios app_user_id could be anyhting else
	SELECT
		app_user_id,
		name,
		last_name,
		ROW_NUMBER() OVER (ORDER BY app_user_id) AS n
	FROM app_user
	WHERE "role" = 'Regular'
	ORDER BY app_user_id
	LIMIT 20
),
generate_payment_method_from_users AS (
	SELECT
		app_user_id,
		au.name  || ' ' || au.last_name AS card_holder_name,
		LPAD(FLOOR(RANDOM() * 10000)::TEXT, 4, '0') AS last_four_digits,	-- generate random 4 digits, LPAD makes sure to have 4 digits length, Random generates from 0 to 1, multipling my 10000 makes 0.99 = 99 and Lpad makes it 0099
		'placeholder-payment-Token-' || au.n AS payment_token,
		CASE                                                              -- I decided to use Random as well to create a True or False with approaching 50% probability each, to select the cardbrand
			WHEN RANDOM() < 0.5 THEN 'Visa'
			ELSE 'Mastercard'
			END AS card_brand,
		FLOOR(RANDOM() * 12 + 1)::INT AS expiration_month,                -- The same priciple leveraging Random to produce months
		FLOOR(RANDOM() * 5 + 2027)::INT AS expiration_year,
		alias,
		ROW_NUMBER() OVER (ORDER BY au.app_user_id) AS n                  -- Using this window function to have a 1..20 sequence and generate the payment token
	FROM numbered_users au
	JOIN twenty_aliases al ON au.n = al.n   
	ORDER BY au.app_user_id
)
INSERT INTO payment_method(      -- Insert the dynamically generated data into payment_method
		app_user_id,
		card_holder_name,
		last_four_digits,
		payment_token,
		card_brand,
		expiration_month,
		expiration_year,
		alias
	)
SELECT
	app_user_id,
	card_holder_name,
	last_four_digits,
	payment_token,
	card_brand,
	expiration_month,
	expiration_year,
	alias
FROM generate_payment_method_from_users;

-- Comprobate insertion.
-- Commented to not flood the PowerShell when running this seeding
-- SELECT * FROM payment_method;