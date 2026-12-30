\set ON_ERROR_STOP on
\connect airbnb_db

-- I want all seeding files to succeed or fail together
-- However, remember that postgres do not reset the Automated Generated IDs
-- If an error occurs, is better to drop the schemas and restart the Automated Generated IDs
-- Otherwise the TEST would fail due to incorrect Ids matching
BEGIN TRANSACTION; 

\ir ../seed/001_1_users.sql
\ir ../seed/001_2_users_profile_pictures.sql
\ir ../seed/002_phones.sql
\ir ../seed/003_address.sql
\ir ../seed/004_user_addresses.sql
\ir ../seed/005_payment_method.sql
\ir ../seed/006_host_application.sql
\ir ../seed/007_host_application_trail.sql
\ir ../seed/008_host_document.sql
\ir ../seed/009_host_bank_account.sql
\ir ../seed/010_host_tax_information.sql
\ir ../seed/011_accommodation.sql
\ir ../seed/012_accommodation_address.sql
\ir ../seed/013_amenity.sql
\ir ../seed/015_accommodation_amenity.sql
\ir ../seed/016_availability_block.sql
\ir ../seed/017_accommodation_photo.sql
\ir ../seed/018_rate.sql
\ir ../seed/019_1_reservation.sql
\ir ../seed/019_2_reservation_totals_json.sql
\ir ../seed/020_review.sql
\ir ../seed/021_payment.sql
\ir ../seed/022_refund.sql
\ir ../seed/023_payout.sql
\ir ../seed/024_phase2_feedback_update_commissions.sql
\ir ../seed/030_social_account.sql
\ir ../seed/031_social_connection.sql

COMMIT;