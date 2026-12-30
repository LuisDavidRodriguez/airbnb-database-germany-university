-- Create 20 synthetic tax_identification_number and JOIN them with app user
WITH app_user_data AS (
	SELECT
		app_user_id,
		ROW_NUMBER() OVER (ORDER BY app_user_id) AS n
	FROM app_user
	WHERE role = 'Regular'
	ORDER BY app_user_id
),
generated_tax_identification_number(tax_identification_number, n) AS (
	VALUES
	('TEST941116A01', 1),
    ('TEST950321A02', 2),
    ('TEST920712A03', 3),
    ('TEST980509A04', 4),
    ('TEST891203A05', 5),
    ('TEST960824A06', 6),
    ('TEST910215A07', 7),
    ('TEST970630A08', 8),
    ('TEST871018A09', 9),
    ('TEST930427A10', 10),
    ('TEST000111A11', 11),
    ('TEST950905A12', 12),
    ('TEST900319A13', 13),
    ('TEST991122A14', 14),
    ('TEST880714A15', 15),
    ('TEST961208A16', 16),
    ('TEST940617A17', 17),
    ('TEST920228A18', 18),
    ('TEST970810A19', 19),
    ('TEST010525A20', 20)
)

INSERT INTO host_tax_information (
	tax_identification_number,
	app_user_id
)
SELECT
	tax_identification_number,
	app_user_id
FROM app_user_data u
JOIN generated_tax_identification_number g ON u.n = g.n
ORDER BY app_user_id;

-- Validate insertion
-- SELECT * FROM host_tax_information ORDER BY host_tax_information_id; 
-- Commented to not flood the PowerShell console