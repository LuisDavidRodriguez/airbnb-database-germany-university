ALTER TABLE reservation
ADD checked_in_at TIMESTAMPTZ; -- Since we operate internationally we use TZ to represent an unambiguous arrival times accross different time zones.