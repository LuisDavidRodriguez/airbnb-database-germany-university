DO $$
	BEGIN
		-- TEST 01
		-- Scenario: Insert an account referencing a nonexistent user.
		-- Expected result:
		-- Rejected — foreign key violation.
		-- insert or update on table "social_account" violates foreign key constraint "fk_app_user_id" (23503)
		BEGIN
			
			
			INSERT INTO social_account(app_user_id,	provider, external_account_id) 
				VALUES 
					(500,	'Instagram',	'x9855u19');
			
			-- This line shouldn't be reached by the postgree engine.
			RAISE EXCEPTION 'TEST 01 FAILED';
			
		EXCEPTION
			WHEN foreign_key_violation THEN 
				RAISE NOTICE 'TEST 01 PASSED: % (%)', SQLERRM, SQLSTATE;		
		
		END;
		
		-- TEST 02
		-- Scenario: Insert an unsupported social network provider.
		-- Expected result:
		-- Rejected — check constraint violation.
		-- new row for relation "social_account" violates check constraint "ck_provider" (23514)
		BEGIN
			
			
			INSERT INTO social_account(app_user_id,	provider, external_account_id) 
				VALUES 
					(1,	'NON_Existent',	'x9855u19');
			
			-- This line shouldn't be reached by the postgree engine.
			RAISE EXCEPTION 'TEST 02 FAILED';
			
		EXCEPTION
			WHEN check_violation THEN 
				RAISE NOTICE 'TEST 02 PASSED: % (%)', SQLERRM, SQLSTATE;		
		
		END;
		
		-- TEST 03
		-- Scenario: Link two different accounts from the same provider to one user.
		-- Expected result:
		-- Rejected — unique constraint violation.
		-- duplicate key value violates unique constraint "uq_only_one_same_provider_per_account" (23505)
		BEGIN
			
			
			INSERT INTO social_account(app_user_id,	provider, external_account_id) 
				VALUES 
					(1,	'Instagram',	'x9855u19'),
					(1,	'Instagram',	'x9855u19'); -- add to the same user an extra account of the same provider

			
			-- This line shouldn't be reached by the postgree engine.
			RAISE EXCEPTION 'TEST 03 FAILED';
			
		EXCEPTION
			WHEN unique_violation THEN 
				RAISE NOTICE 'TEST 03 PASSED: % (%)', SQLERRM, SQLSTATE;		
		
		END;
		
		-- TEST 04
		-- Scenario: Link the same external account from the same provider to two different users.
		-- Expected result:
		-- Rejected — unique constraint violation.
		-- duplicate key value violates unique constraint "uq_provider_and_external_account_id" (23505)
		BEGIN
			
			
			INSERT INTO social_account(app_user_id,	provider, external_account_id) 
				VALUES 
					(1,	'Instagram',	'x9855u19'),
					(2,	'Instagram',	'x9855u19'); -- Both users have the same external_account_id with same provider 

			
			-- This line shouldn't be reached by the postgree engine.
			RAISE EXCEPTION 'TEST 04 FAILED';
			
		EXCEPTION
			WHEN unique_violation THEN 
				RAISE NOTICE 'TEST 04 PASSED: % (%)', SQLERRM, SQLSTATE;		
		
		END;
		
		-- TEST 05
		-- Scenario: Modify the provider of an existing social account.
		-- Expected result:
		--	Rejected — provider is immutable.
		-- The record cannot be updated with a different provider it was originally created. (23514)
		BEGIN
			
			
			INSERT INTO social_account(app_user_id,	provider, external_account_id) 
				VALUES 
					(1,	'Instagram',	'x9855u19');
					
			UPDATE social_account
			SET provider = 'Facebook' -- Attempt to update from Instagram to Facebook
			WHERE app_user_id = 1;

			
			-- This line shouldn't be reached by the postgree engine.
			RAISE EXCEPTION 'TEST 05 FAILED';
			
		EXCEPTION
			WHEN check_violation THEN 
				RAISE NOTICE 'TEST 05 PASSED: % (%)', SQLERRM, SQLSTATE;		
		
		END;
		
		-- TEST 06
		-- Scenario: Modify the external account identifier.
		-- Expected result:
		-- Rejected — external account identifier is immutable.
		-- The record cannot be updated with a different external_account_id it was originally created. (23514)
		BEGIN
			
			
			INSERT INTO social_account(app_user_id,	provider, external_account_id) 
				VALUES 
					(1,	'Instagram',	'x9855u19');
					
			UPDATE social_account
			SET external_account_id = 'ww5855' -- Attempt to update external_account_id
			WHERE app_user_id = 1;

			
			-- This line shouldn't be reached by the postgree engine.
			RAISE EXCEPTION 'TEST 06 FAILED';
			
		EXCEPTION
			WHEN check_violation THEN 
				RAISE NOTICE 'TEST 06 PASSED: % (%)', SQLERRM, SQLSTATE;		
		
		END;
		
		-- TEST 07
		-- Scenario: Transfer an existing social account to another user.
		-- Expected result:
		-- Rejected — account ownership is immutable.
		-- The record cannot be updated with a different app_user_id it was originally created. (23514)
		BEGIN
			
			
			INSERT INTO social_account(app_user_id,	provider, external_account_id) 
				VALUES 
					(1,	'Instagram',	'x9855u19');
					
			UPDATE social_account
			SET app_user_id = 2 -- Attempt to transfer the account ownership 
			WHERE app_user_id = 1;

			
			-- This line shouldn't be reached by the postgree engine.
			RAISE EXCEPTION 'TEST 07 FAILED';
			
		EXCEPTION
			WHEN check_violation THEN 
				RAISE NOTICE 'TEST 07 PASSED: % (%)', SQLERRM, SQLSTATE;		
		
		END;		
	END;
$$;

-- POSITIVE INSERTION TESTS
--TEST 8
-- Scenario: Link a valid social account to an existing user.
-- Expected result: Insertion succeeds.
BEGIN TRANSACTION;

	INSERT INTO social_account(app_user_id,	provider, external_account_id) 
		VALUES 
			(1,	'Instagram',	'x9855u19')
	RETURNING *;

ROLLBACK;

--TEST 9
-- Scenario: Link accounts from different providers to the same user.
-- Expected result: Insertion succeeds.
BEGIN TRANSACTION;
	INSERT INTO social_account(app_user_id,	provider, external_account_id) 
		VALUES 
			(1,	'Instagram',	'x9855u19'),
			(1,	'Facebook',	'ZZ19')
	RETURNING *;
ROLLBACK;

--TEST 10
-- Scenario: Register the same external identifier under different providers.
-- Expected result: Insertion succeeds.
BEGIN TRANSACTION;
	INSERT INTO social_account(app_user_id,	provider, external_account_id) 
		VALUES 
			(1,	'Instagram',	'x9855u19'),
			(1,	'Facebook',	'x9855u19')
	RETURNING *;
ROLLBACK;

--TEST 11
-- Scenario: Update an immutable attribute without changing its value.
-- Expected result: Update succeeds.
BEGIN TRANSACTION;
	INSERT INTO social_account(app_user_id,	provider, external_account_id) 
		VALUES 
			(1,	'Instagram',	'x9855u19');
	
	UPDATE social_account
	SET app_user_id = 1,		-- Updating immutable attribute to the same value it was created should succeed
		provider = 'Instagram', -- Updating immutable attribute to the same value it was created should succeed
		external_account_id = 'x9855u19' -- Updating immutable attribute to the same value it was created should succeed
	WHERE app_user_id = 1
	RETURNING *;
ROLLBACK;
