-- Invocation with positional arguments
SELECT * FROM calculate_expected_host_income(6, '2027-09-26', '2027-10-03');

-- Invocation with named arguments
SELECT * FROM calculate_expected_host_income(p_accommodation_id => 6, p_start_date => '2027-09-26', p_end_date => '2027-10-03');

-- You can see the rates to adjust your p_start_date and p_end_date arguments
SELECT * FROM rate WHERE accommodation_id = 6