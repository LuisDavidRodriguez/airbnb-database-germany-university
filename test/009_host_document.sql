-- Validate one-to-many relationship
-- SELECT
-- 	ha.app_user_id,
-- 	d.host_application_id,
-- 	d.document_type,
-- 	d.document_content,
-- 	d.expiration_date,
-- 	d.is_valid,
-- 	d.mime_type,
-- 	ha.application_date,
-- 	au."name",
-- 	au.email
-- FROM host_document d
-- JOIN host_application ha ON ha.host_application_id = d.host_application_id
-- JOIN app_user au ON ha.app_user_id = au.app_user_id;

DO $$
BEGIN

	-- TEST 01
	-- Scenario: Attempt to register to a nonexistent host_application_id 
	-- Expected result: Insertion fails
	-- insert or update on table "host_document" violates foreign key constraint "fk_host_application" (23503)
	BEGIN
	
		INSERT INTO host_document(host_application_id, document_type, document_content, expiration_date,	is_valid, mime_type)
		VALUES 
			('5000' , 'Identity Document', 'ABC', '2032-12-19', TRUE, 'application/pdf');
		
		RAISE EXCEPTION 'TEST 01 FAILED: record inserted';
			
		EXCEPTION
			WHEN foreign_key_violation THEN 
				RAISE NOTICE 'TEST 01 PASSED: % (%)', SQLERRM, SQLSTATE;
	END;
	
	-- TEST 02
	-- Scenario: Attempt to viloate mime_type check constraint
	-- Expected result: Insertion fails
	-- new row for relation "host_document" violates check constraint "ck_mime_type" (23514)
	BEGIN
	
		INSERT INTO host_document(host_application_id, document_type, document_content, expiration_date,	is_valid, mime_type)
		VALUES 
			('21' , 'Identity Document', 'ABC', '2032-12-19', TRUE, 'NonexistentMimeType');
		
		RAISE EXCEPTION 'TEST 02 FAILED: record inserted';
			
		EXCEPTION
			WHEN check_violation THEN 
				RAISE NOTICE 'TEST 02 PASSED: % (%)', SQLERRM, SQLSTATE;
	END;
END;
$$;

-- TEST 03 
-- correct insertion
-- Scenario Successful insertion
-- Expected result: New record inserted
BEGIN TRANSACTION;
	INSERT INTO host_document(host_application_id, document_type, document_content, expiration_date,	is_valid, mime_type)
		VALUES 
			('21' , 'Identity Document', 'ABC', '2032-12-19', TRUE, 'application/pdf')
	RETURNING *;
ROLLBACK;