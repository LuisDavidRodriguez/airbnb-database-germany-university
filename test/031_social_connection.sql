DO $$
	BEGIN
		-- TEST 01
		-- Scenario: Initiating account does not exist.
		-- Expected result:
		-- Rejected — foreign key violation.
		-- insert or update on table "social_connection" violates foreign key constraint "fk_social_account_id" (23503)
		BEGIN
			INSERT INTO social_connection(social_account_id, connected_account_id) 
				VALUES 
					(500,	7);
			
			-- This line shouldn't be reached by the postgree engine.
			RAISE EXCEPTION 'TEST 01 FAILED';
			
			EXCEPTION
				WHEN foreign_key_violation THEN 
					RAISE NOTICE 'TEST 01 PASSED: % (%)', SQLERRM, SQLSTATE;	
		
		END;
		
		-- TEST 02
		-- Scenario: Connected account does not exist.
		-- Expected result:
		-- Rejected — foreign key violation.
		-- insert or update on table "social_connection" violates foreign key constraint "fk_connected_account_id" (23503)
		BEGIN
			INSERT INTO social_connection(social_account_id, connected_account_id) 
				VALUES 
					(7,	500);
			
			-- This line shouldn't be reached by the postgree engine.
			RAISE EXCEPTION 'TEST 02 FAILED';
			
			EXCEPTION
				WHEN foreign_key_violation THEN 
					RAISE NOTICE 'TEST 02 PASSED: % (%)', SQLERRM, SQLSTATE;		
		
		END;
		
		-- TEST 03
		-- Scenario: Insert an existing directed connection.
		-- Expected result:
		-- Rejected — Composite primary key violation.
		-- duplicate key value violates unique constraint "social_connection_pkey" (23505)
		BEGIN
			-- SELECT * FROM social_connection
			-- social_account = 7 and socia_account 11 are already connected
			INSERT INTO social_connection(social_account_id, connected_account_id) 
				VALUES 
					(7,	11);
			
			-- This line shouldn't be reached by the postgree engine.
			RAISE EXCEPTION 'TEST 03 FAILED';
			
			EXCEPTION
				WHEN unique_violation THEN 
					RAISE NOTICE 'TEST 03 PASSED: % (%)', SQLERRM, SQLSTATE;		
		
		END;
		
		-- TEST 04
		-- Scenario: An account attempts to follow itself.
		-- Expected result:
		-- Rejected — Check constraint violation.
		-- new row for relation "social_connection" violates check constraint "ck_an_account_cannot_follow_itself" (23514)
		BEGIN
			-- SELECT * FROM social_connection
			-- social_account = 7 cannot connect to itself
			INSERT INTO social_connection(social_account_id, connected_account_id) 
				VALUES 
					(7,	7);
			
			-- This line shouldn't be reached by the postgree engine.
			RAISE EXCEPTION 'TEST 04 FAILED';
			
			EXCEPTION
				WHEN check_violation THEN 
					RAISE NOTICE 'TEST 04 PASSED: % (%)', SQLERRM, SQLSTATE;		
		
		END;
		
		-- TEST 05
		-- Scenario: Connect accounts from different providers.
		-- Expected result:
		-- Rejected — Same-provider TRIGGER rejects insertion..
		-- The social_accounts cannot have different providers, Provider 1; Facebook, Provider 2: Instagram (23514)
		BEGIN
			-- SELECT * FROM social_account
			-- social_account = 1 Is facebook
			-- social_account = 2 is instagram
			INSERT INTO social_connection(social_account_id, connected_account_id) 
				VALUES 
					(1,	2);
			
			-- This line shouldn't be reached by the postgree engine.
			RAISE EXCEPTION 'TEST 05 FAILED';
			
			EXCEPTION
				WHEN check_violation THEN 
					RAISE NOTICE 'TEST 05 PASSED: % (%)', SQLERRM, SQLSTATE;		
		
		END;
		
		-- TEST 06
		-- Scenario: Update the connected account to one from a different provider.
		-- Expected result:
		-- Rejected — Same-provider trigger rejects update.
		-- The social_accounts cannot have different providers, Provider 1; Facebook, Provider 2: Instagram (23514)
		BEGIN
			-- SELECT * FROM social_account
			-- SELECT * FROM social_connection
			-- social_account = 7 Is Instagram
			-- social_account = 11 is instagram
			-- social_account = 1 is Facebook
			UPDATE social_connection
			SET connected_account_id = 1 -- try to update the orginal account
			WHERE social_account_id = 7 AND connected_account_id = 11;
			
			-- This line shouldn't be reached by the postgree engine.
			RAISE EXCEPTION 'TEST 06 FAILED';
			
			EXCEPTION
				WHEN check_violation THEN 
					RAISE NOTICE 'TEST 06 PASSED: % (%)', SQLERRM, SQLSTATE;		
		
		END;
		
		-- TEST 07
		-- Scenario: Update the connected account to one from a different provider.
		-- Expected result:
		-- Rejected — Same-provider trigger rejects update.
		-- The social_accounts cannot have different providers, Provider 1; LinkedIn, Provider 2: Instagram (23514)
		BEGIN
			-- SELECT * FROM social_account
			-- SELECT * FROM social_connection
			-- social_account = 7 Is Instagram
			-- social_account = 11 is instagram
			-- social_account = 3 is LinkedIn
			UPDATE social_connection
			SET social_account_id = 3 -- try to update the orginal account
			WHERE social_account_id = 7 AND connected_account_id = 11;
			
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
-- Scenario: Insert a valid same-provider connection (2, 5).
-- Expected result: Insertion succeeds; no reverse connection is automatically created.
BEGIN TRANSACTION;

	INSERT INTO social_connection(social_account_id, connected_account_id) 
	VALUES 
		(2,	5)
	RETURNING *;

ROLLBACK;

--TEST 9
-- Scenario: Insert a valid both (2, 5) and (5, 2).
-- This demostrates Directional follow,
-- 2 can follows 5, and 5 can also follow 2
-- Expected result: Both connections coexist.
BEGIN TRANSACTION;

	INSERT INTO social_connection(social_account_id, connected_account_id) 
	VALUES 
		(2,	5),
		(5, 2)
	RETURNING *;

ROLLBACK;

--TEST 9
-- Scenario: Update (7, 11) to (7, 2).
-- Expected result: Update succeeds because both accounts belong to Instagram.
BEGIN TRANSACTION;

	UPDATE social_connection
	SET
		social_account_id = 7,
		connected_account_id = 2
	WHERE social_account_id = 7 AND connected_account_id = 11
	RETURNING *;

ROLLBACK;

--TEST 10
-- Testing Delete on Cascade
-- Scenario: Delete social account should delete incoming and outgoing connections
-- Expected result: All incoming and outgoing connections referencing account 11 are automatically deleted.
BEGIN TRANSACTION;
	DO $$

		DECLARE 
			number_of_existing_connections BIGINT;
			account_id_to_be_deleted social_account.social_account_id%type := 11;
		BEGIN
			SELECT
				COUNT(social_account_id) INTO number_of_existing_connections
			FROM social_connection
			WHERE (social_account_id = account_id_to_be_deleted
			OR connected_account_id = account_id_to_be_deleted);
				
				
			IF number_of_existing_connections > 0 THEN 
				RAISE NOTICE 'number_of_existing_connnections BEFORE deleting for account: % are: %', account_id_to_be_deleted, number_of_existing_connections;
			ELSE
				RAISE EXCEPTION 'Connections for account % are already 0 test cannot proceed', account_id_to_be_deleted;
			END IF;
				
			-- DELETE THE SOCIAL ACCOUNT SHOULD TRIGER ON DELETE CASCADE!
			DELETE FROM social_account
			WHERE social_account_id = account_id_to_be_deleted;
				
			SELECT
				COUNT(social_account_id) INTO number_of_existing_connections
			FROM social_connection
			WHERE (social_account_id = account_id_to_be_deleted
			OR connected_account_id = account_id_to_be_deleted);
				
			RAISE NOTICE 'number_of_existing_connnections AFTER deleting for account: % are: %', account_id_to_be_deleted, number_of_existing_connections;
				
			IF number_of_existing_connections = 0 THEN 
				RAISE NOTICE 'TEST 10 PASSED all connections where deleted';
			ELSE
				RAISE EXCEPTION 'TEST 10 FAILED connections were no deleted ';
			END IF;
		END;
		
	$$;
ROLLBACK;