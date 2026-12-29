-- This file can be run manually to create all the schemas
\set ON_ERROR_STOP on
\connect airbnb_db

\ir ../sql/V001__create_app_user.sql
\ir ../sql/V002__create_phone.sql
\ir ../sql/V003__create_address.sql
\ir ../sql/V004__create_user_address.sql
\ir ../sql/V005__create_payment_method.sql
\ir ../sql/V006__create_host_application.sql
\ir ../sql/V007__create_host_application_trail.sql
\ir ../sql/V008__create_host_document.sql
\ir ../sql/V009__create_host_bank_account.sql
\ir ../sql/V010__create_host_tax_information.sql
\ir ../sql/V011__create_accommodation.sql
\ir ../sql/V012__create_accommodation_address.sql
\ir ../sql/V013__create_amenity.sql
\ir ../sql/V014__rename_ammenity_to_amenity.sql
\ir ../sql/V015__create_accommodation_amenity.sql
\ir ../sql/V016__create_availability_block.sql
\ir ../sql/V017__create_accommodation_photo.sql
\ir ../sql/V018__create_rate.sql
\ir ../sql/V019__create_reservation.sql
\ir ../sql/V020__create_review.sql
\ir ../sql/V021__create_payment.sql
\ir ../sql/V022__create_refund.sql
\ir ../sql/V023__create_payout.sql
\ir ../sql/V024__fix_accommodation_status_constraint.sql
\ir ../sql/V025__create_reservation_pricing_view.sql
\ir ../sql/V026__add_checked_in_at_to_reservation.sql
\ir ../sql/V027__enforce_payout_timing.sql
\ir ../sql/V028__validate_refunds_amount.sql
\ir ../sql/V029__validate_review_author.sql
\ir ../sql/V030__create_social_account.sql
\ir ../sql/V031__create_social_connection.sql
\ir ../sql/V032__create_view_social_network_reviews.sql
\ir ../sql/V033__create_host_income_calculator.sql
\ir ../sql/V034__fix_validate_review_author.sql
