-- This schema is related to app_user then I'll create a CTE to populate using app_user_ids and satisfy FK constraint.
WITH app_user_data AS (
  SELECT
    app_user_id,
    ROW_NUMBER() OVER (ORDER BY app_user_id) AS n,
    name,
    last_name
  FROM app_user
  WHERE role = 'Regular'
  LIMIT 20
),
generated_aliases(alias, n) AS (
  VALUES
    ('Main Checking', 1),
    ('Savings Account', 2),
    ('Salary Account', 3),
    ('Business Account', 4),
    ('Personal Checking', 5),
    ('Travel Savings', 6),
    ('Family Account', 7),
    ('Emergency Fund', 8),
    ('Rental Income', 9),
    ('Primary Bank', 10),
    ('Everyday Banking', 11),
    ('Joint Account', 12),
    ('Property Income', 13),
    ('Vacation Savings', 14),
    ('Household Expenses', 15),
    ('Secondary Account', 16),
    ('Online Banking', 17),
    ('Host Payouts', 18),
    ('Monthly Expenses', 19),
    ('Backup Account', 20)  
)
INSERT INTO host_bank_account(
  app_user_id,
  bank_account_holder,
  bank_account_token,
  alias,
  is_primary,
  is_valid
)
SELECT
  app_user_id,
  name ||' '|| last_name AS bank_account_holder,
  'Syntetic bank account token -' || a.n AS bank_account_token,
  alias,
  TRUE,
  TRUE
FROM app_user_data a
JOIN generated_aliases g ON g.n = a.n
ORDER BY app_user_id;

-- Comprobate the insertion
-- SELECT * FROM host_bank_account ORDER BY host_bank_account_id;
-- Commented to not flood the PowerShell console