CREATE TABLE social_connection (
  social_account_id BIGINT NOT NULL,
  connected_account_id BIGINT NOT NULL,

  PRIMARY KEY (social_account_id, connected_account_id),

  CONSTRAINT fk_social_account_id FOREIGN KEY (social_account_id)
    REFERENCES social_account(social_account_id)
      ON DELETE CASCADE,

  CONSTRAINT fk_connected_account_id FOREIGN KEY (connected_account_id)
    REFERENCES social_account(social_account_id)
      ON DELETE CASCADE, -- When the social_account_id is deleted we want to remove automatically the conections!

  CONSTRAINT ck_an_account_cannot_follow_itself
    CHECK(social_account_id <> connected_account_id)
);

-- This function should validate that the accounts to be connected have the same provider
-- Maybe I could have avoided this trigger by adding an extra attribute to the social_connection table in such a way
-- that a CHECK constraint can do it, but that would add redundant fields.
CREATE FUNCTION validate_same_provider()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
  DECLARE
    provider_initiating_the_connection social_account.provider%TYPE;    -- I learned that I can use the %TYPE keyword to let postgres link the current type
    provider_being_followed social_account.provider%TYPE; -- in that way we decouple, if the type is updated in social_account
  BEGIN
    -- get the provider from social_account
    SELECT
      provider INTO provider_initiating_the_connection
    FROM social_account
    WHERE social_account_id = NEW.social_account_id;

    SELECT
      provider INTO provider_being_followed
    FROM social_account
    WHERE social_account_id = NEW.connected_account_id;

    IF provider_initiating_the_connection <> provider_being_followed THEN
      RAISE EXCEPTION 'The social_accounts cannot have different providers, Provider 1; %, Provider 2: %', provider_initiating_the_connection, provider_being_followed
        USING ERRCODE = '23514';
    END IF;

    RETURN NEW;
  END;
$$;

CREATE TRIGGER trg_validate_same_provider
BEFORE INSERT OR UPDATE ON social_connection
FOR EACH ROW
EXECUTE FUNCTION validate_same_provider();