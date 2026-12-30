-- If any of our tests fails, the exception won't be caught and thi execution should stop.
\set ON_ERROR_STOP on
\connect airbnb_dev

\ir ../test/001_app_user.sql
\ir ../test/002_phone.sql
\ir ../test/003_address.sql
\ir ../test/004_user_address.sql
\ir ../test/005_accommodation_address.sql
\ir ../test/006_payment_method.sql
\ir ../test/007_host_application.sql
\ir ../test/008_host_application_trail.sql
\ir ../test/009_host_document.sql
\ir ../test/010_host_bank_account.sql
\ir ../test/011_host_tax_information.sql
\ir ../test/012_accommodation.sql
\ir ../test/013_amenity.sql
\ir ../test/014_accommodation_amenity.sql
\ir ../test/015_availability_block.sql
\ir ../test/016_accommodation_photo.sql
\ir ../test/017_rate.sql
\ir ../test/018_reservation.sql
\ir ../test/019_review.sql
\ir ../test/020_payment.sql
\ir ../test/021_refund.sql
\ir ../test/022_payout.sql
\ir ../test/023_enforce_payout_timing.sql
\ir ../test/024_validate_refunds_amount.sql
\ir ../test/025_validate_review_author.sql
\ir ../test/030_social_account.sql
\ir ../test/031_social_connection.sql
-- \ir ../test/032_demostrate_three_ternary_relationships.sql -- Remove this visual test, it only clutters the Terminal