-- Demonstration! :D Just consume the view with the current app_user logged in
-- and should return reviews of those users connected through social_accounts
SELECT *
FROM vw_view_social_network_reviews
WHERE initiating_connection_user_id = 6;