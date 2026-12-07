CREATE TABLE accommodation_amenity(
  accommodation_id BIGINT NOT NULL,
  amenity_id BIGINT NOT NULL,

  PRIMARY KEY(accommodation_id, amenity_id), -- Junction table to hold many to many relationships between accommodation and amenity.
  
  CONSTRAINT fk_accommodation_id FOREIGN KEY(accommodation_id)
    REFERENCES accommodation(accommodation_id),

  CONSTRAINT fk_amenity_id FOREIGN KEY(amenity_id)
    REFERENCES amenity(amenity_id)
);