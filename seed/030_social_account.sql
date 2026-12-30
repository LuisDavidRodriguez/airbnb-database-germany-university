-- For the data seeding
-- I'd like to leave some users without social_accounts
-- Give to some just 1 account
-- And to others 2 or 3

WITH users AS (
	SELECT 
		app_user_id,
		ROW_NUMBER() OVER (ORDER BY app_user_id) AS n
	FROM app_user
	WHERE "role" = 'Regular'
),
selected_users AS (
	SELECT
		app_user_id,
		n
	FROM users 
	WHERE users.n > 2  -- Do not assign to user n=1 and n=2 a social account
),
syntehtic_social_accounts (n, provider, external_account_id) AS (
	VALUES
		(3,  'Facebook',  'fb_demo_10487231'),

        (4,  'Instagram', 'ig_demo_78234109'),
        (4,  'LinkedIn',  'li_demo_A7k29X'),

        (5,  'Facebook',  'fb_demo_10928462'),
        (5,  'Instagram', 'ig_demo_82910473'),
        (5,  'LinkedIn',  'li_demo_B9m41P'),

        (6,  'Instagram', 'ig_demo_73928461'),

        (7,  'Facebook',  'fb_demo_10284739'),
        (7,  'LinkedIn',  'li_demo_C3r82K'),

        (8,  'Facebook',  'fb_demo_10839271'),
        (8,  'Instagram', 'ig_demo_84729103'),
        (8,  'LinkedIn',  'li_demo_D5t19M'),

        (9,  'LinkedIn',  'li_demo_E8p62N'),

        (10, 'Facebook',  'fb_demo_10723841'),
        (10, 'Instagram', 'ig_demo_79283714'),

        (11, 'Facebook',  'fb_demo_10648293'),
        (11, 'Instagram', 'ig_demo_83927104'),
        (11, 'LinkedIn',  'li_demo_F2x47R'),

        (12, 'Facebook',  'fb_demo_10392741'),

        (13, 'Instagram', 'ig_demo_74928361'),
        (13, 'LinkedIn',  'li_demo_G6n31T'),

        (14, 'Facebook',  'fb_demo_10582739'),
        (14, 'Instagram', 'ig_demo_89273410'),
        (14, 'LinkedIn',  'li_demo_H4v92J'),

        (15, 'Instagram', 'ig_demo_78392164'),

        (16, 'Facebook',  'fb_demo_10937482'),
        (16, 'LinkedIn',  'li_demo_J7k53W'),

        (17, 'Facebook',  'fb_demo_10293847'),
        (17, 'Instagram', 'ig_demo_81273946'),
        (17, 'LinkedIn',  'li_demo_K9b21Q'),

        (18, 'LinkedIn',  'li_demo_L3m84Z'),

        (19, 'Facebook',  'fb_demo_10749283'),
        (19, 'Instagram', 'ig_demo_84927361'),

        (20, 'Facebook',  'fb_demo_10619384'),
        (20, 'Instagram', 'ig_demo_79384712'),
        (20, 'LinkedIn',  'li_demo_M5r76Y')
)

INSERT INTO social_account (
	app_user_id,
	provider,
	external_account_id
) 
SELECT
	u.app_user_id,
	sa.provider,
	sa.external_account_id
FROM selected_users u
JOIN syntehtic_social_accounts sa ON u.n = sa.n;

-- RETURNING *;
-- Commented to not flood the PowerShell console