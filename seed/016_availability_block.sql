-- Create 20 Sinthetic availability block, will be joined with accommodation
-- using ROW_NUMBER()
WITH synthetic_availability_blocks (
    n,
    valid_from,
    valid_to,
    comments
) AS (
    VALUES
        (1, '2027-01-05', '2027-01-12', 'Property maintenance'),
        (2, '2027-01-15', '2027-01-22', 'Private family vacation'),
        (3, '2027-02-01', '2027-02-08', 'Interior renovations'),
        (4, '2027-02-10', '2027-02-15', 'Plumbing maintenance'),
        (5, '2027-02-20', '2027-03-01', 'Owner personal use'),
        (6, '2027-03-05', '2027-03-12', 'Garden maintenance'),
        (7, '2027-03-15', '2027-03-20', 'Furniture replacement'),
        (8, '2027-04-01', '2027-04-10', 'Electrical maintenance'),
        (9, '2027-04-12', '2027-04-18', 'Property inspection'),
        (10, '2027-04-20', '2027-04-27', 'Seasonal maintenance'),
        (11, '2027-05-01', '2027-05-08', 'Heating system repairs'),
        (12, '2027-05-10', '2027-05-15', 'Owner personal use'),
        (13, '2027-05-20', '2027-05-28', 'Kitchen renovation'),
        (14, '2027-06-01', '2027-06-07', 'Window replacement'),
        (15, '2027-06-10', '2027-06-18', 'Private family gathering'),
        (16, '2027-07-01', '2027-07-10', 'Air conditioning maintenance'),
        (17, '2027-07-15', '2027-07-22', 'Annual property inspection'),
        (18, '2027-08-01', '2027-08-08', 'Bathroom renovation'),
        (19, '2027-08-15', '2027-08-25', 'Owner vacation'),
        (20, '2027-09-01', '2027-09-10', 'Scheduled deep cleaning')
),
accommodation_data AS (
	SELECT
		accommodation_id,
		ROW_NUMBER() OVER (ORDER BY accommodation_id) AS n
	FROM accommodation
)
INSERT INTO availability_block (
	accommodation_id,
	valid_from,
	valid_to,
	comments
)
SELECT
	accommodation_id,
	valid_from::DATE AS valid_from,
	valid_to::DATE AS valid_to,
	comments
FROM accommodation_data a
JOIN synthetic_availability_blocks s ON a.n = s.n;