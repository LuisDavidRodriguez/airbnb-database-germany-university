-- Validate one-to-many relationship
-- SELECT
--     hb.app_user_id,
--     hb.bank_account_holder,
--     hb.bank_account_token,
--     hb.alias,
--     hb.is_primary,
--     hb.is_valid,
--     au.email
-- FROM host_bank_account hb
-- JOIN app_user au ON hb.app_user_id = au.app_user_id;

-- TESTS: host_bank_account
DO $$
BEGIN

    -- TEST 01
    -- Scenario: Attempt to register a bank account to a nonexistent user_id.
    -- Expected result: Foreign key constraint violation (23503).
    BEGIN

        INSERT INTO host_bank_account(app_user_id, bank_account_holder, bank_account_token, alias, is_primary, is_valid)
        VALUES
            (10005, 'Luis Garcia', 'test-token', 'test-alias', FALSE, TRUE);

        -- This line shouldn't be reached by the PostgreSQL engine.
        RAISE EXCEPTION 'TEST 01 FAILED: invalid user_id was accepted';

        EXCEPTION
            WHEN foreign_key_violation THEN
                RAISE NOTICE 'TEST 01 PASSED: % (%)', SQLERRM, SQLSTATE;
    END;

    -- TEST 02
    -- Scenario: Attempt to register another primary bank account, testing the PARTIAL INDEX.
    -- Expected result: Duplicate key value violates unique constraint "uq_only_one_primary_account_per_user" (23505).
    BEGIN

        INSERT INTO host_bank_account(app_user_id, bank_account_holder, bank_account_token, alias, is_primary, is_valid)
        VALUES
            (1, 'Luis Garcia', 'test-token', 'test-alias', TRUE, TRUE);

        -- This line shouldn't be reached by the PostgreSQL engine.
        RAISE EXCEPTION 'TEST 02 FAILED: another is_primary account was accepted';

        EXCEPTION
            WHEN unique_violation THEN
                RAISE NOTICE 'TEST 02 PASSED: % (%)', SQLERRM, SQLSTATE;
    END;

END;
$$;

-- TEST 03: host_bank_account
-- Scenario: Successful insertion of a bank account.
-- Expected result: New record inserted.
BEGIN TRANSACTION;
    INSERT INTO host_bank_account(app_user_id, bank_account_holder, bank_account_token, alias, is_primary, is_valid)
    VALUES
        (1, 'Luis Garcia', 'test-token', 'test-alias', FALSE, TRUE)
    RETURNING *;
ROLLBACK;