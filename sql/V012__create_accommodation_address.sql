CREATE TABLE accommodation_address(
  address_id BIGINT NOT NULL PRIMARY KEY,       --inherited from parent address to comply with joined table inheritance.
  accommodation_id BIGINT NOT NULL UNIQUE,      -- One given accommodation can only have 1 address record.

  latitude DOUBLE PRECISION NOT NULL,           -- Our data dictionary sepecifies a typo "latitud" corrected in this schema.
  longitude DOUBLE PRECISION NOT NULL,          -- Our data dictionary sepecifies a typo "longitud" corrected in this schema.

  address_references VARCHAR(200),

  CONSTRAINT fk_address_id FOREIGN KEY(address_id)
    REFERENCES address(address_id),

  CONSTRAINT fk_accommodation_id FOREIGN KEY(accommodation_id)
    REFERENCES accommodation(accommodation_id),

  -- additional constraints not specified in data dictionary.
  CONSTRAINT ck_latitude CHECK (latitude BETWEEN -90 AND 90),
  CONSTRAINT ck_longitude CHECK (longitude BETWEEN -180 AND 180)
);
