INSERT INTO host_application (app_user_id)		--since host_application_id and application_date have default values, I'm going to fill jus using app_user_id
SELECT 
  app_user_id
FROM app_user
WHERE app_user.role = 'Regular'
LIMIT 20;

-- Validate insertions.
-- SELECT * FROM host_application;
-- Commented to not flood the PowerShell console