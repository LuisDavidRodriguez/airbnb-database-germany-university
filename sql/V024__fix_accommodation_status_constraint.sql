-- Correct the typo introduced in V011.
ALTER TABLE accommodation
DROP CONSTRAINT ck_status_in_allowed_values;

ALTER TABLE accommodation
ADD CONSTRAINT ck_status_in_allowed_values
CHECK (
    accommodation_status IN (
        'Draft',
        'Published',
        'Inactive'
    )
);