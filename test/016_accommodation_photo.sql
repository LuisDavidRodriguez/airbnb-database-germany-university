-- Validate one-to-many relationship
-- SELECT
-- 	a."name",
-- 	p.*
-- FROM accommodation_photo p
-- JOIN accommodation a ON a.accommodation_id = p.accommodation_id;

DO $$
BEGIN

	-- TEST 01
	-- Scenario: Nonexistent accommodation IDs must be rejected.
	-- Expected result: insert or update on table "accommodation_photo" violates foreign key constraint "fk_accommodation_id" (23503)
	BEGIN
	
		INSERT INTO accommodation_photo(accommodation_id, photo_content, name, description,	mime_type)
			VALUES (1001, 'ABC', 'Test name', 'Test descriptino',	'image/jpeg');
		
		-- This line shouldn't be reached by the postgree engine.
		RAISE EXCEPTION 'TEST 01 FAILED';
			
		EXCEPTION
			WHEN foreign_key_violation THEN 
				RAISE NOTICE 'TEST 01 PASSED: % (%)', SQLERRM, SQLSTATE;
	END;
	
	-- TEST 02
	-- Scenario: MIME types other than image/jpeg and image/png must be rejected.
	-- Expected result: new row for relation "accommodation_photo" violates check constraint "ck_mime_type" (23514)
	BEGIN
	
		INSERT INTO accommodation_photo(accommodation_id, photo_content, name, description,	mime_type)
			VALUES (6, 'ABC', 'Test name', 'Test description',	'nonExistentMIME');
		
		-- This line shouldn't be reached by the postgree engine.
		RAISE EXCEPTION 'TEST 02 FAILED';
			
		EXCEPTION
			WHEN check_violation THEN 
				RAISE NOTICE 'TEST 02 PASSED: % (%)', SQLERRM, SQLSTATE;
	END;
	
END;
$$;

-- TEST 03
-- Scenario: Verify successful insertion of binary image data.
-- Expected result: A valid photo must be successfully stored as BYTEA.
BEGIN TRANSACTION;

	INSERT INTO accommodation_photo(accommodation_id, photo_content, name, description,	mime_type)
			VALUES (6, decode('PHOTO BYTESojzYSEyZDAAAAABJRU5ErkJggg','base64'), 'Test name', 'Test description',	'image/jpeg')
	RETURNING *;

ROLLBACK;