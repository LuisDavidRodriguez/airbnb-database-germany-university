-- TESTS: address
DO $$
BEGIN

	-- TEST 01
	-- Scenario: Attempt to register an address with repeated ID
	-- Expected result: SQL Error [23505]: ERROR: duplicate key value violates unique constraint "address_pkey"
	BEGIN
	
		INSERT INTO address (address_id, street, neighborhood, city, postal_code, state, country)
		VALUES 
			(1, 'Test street', 'Test neighborhood', 'Test city', '50000', 'Test state', 'Test country');
		
		-- This line shouldn't be reached by the postgree engine.
		RAISE EXCEPTION 'TEST 01 FAILED: Repeated Primar keyy';
			
		EXCEPTION
			WHEN unique_violation THEN 
				RAISE NOTICE 'TEST 01 PASSED: duplicate key value violates unique constraint "address_pkey" (23505)';
	END;
END;
$$;

-- TEST 02 
-- Scenario Successful insertion of an address
-- Expected result: New record inserted
BEGIN TRANSACTION;
	INSERT INTO address (street, neighborhood, city, postal_code, state, country)
		VALUES 
			('Test street', 'Test neighborhood', 'Test city', '50000', 'Test state', 'Test country')
	RETURNING *;
ROLLBACK;