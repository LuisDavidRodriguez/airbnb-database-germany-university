
# Manual Instructions to: create the DB, create the Schemas, Seeding and Run tests!
## Prerequisites:
- PostgreSQL 17 (the project was developed using PostgreSQL 17.3).
- PostgreSQL command-line client (psql).
- Start a new PowerShell instance.
- You will need to have your Postgres user Password in hand.
- Run ```psql --version``` and verify it runs

  > If you encounter this error "The term 'psql' is not recognized as the name..."
![alt text](../docs/images/installation/image-5.png)
 Then we need to provide the path of your Postgres instalation folder and run this command: ``` $env:Path += ";C:\Program Files\PostgreSQL\17\bin" ```, verify the ```psql --version``` runs successfuly

- The `-f` arguments uses relative paths, therefore navigate first to the repository root (use the path where the repository was cloned to). Example: ```cd "C:\Users\<your user name>\airbnb-database-germany-university" ```


 
## 1- Create the airbnb_db
```
psql -U postgres -d postgres -f installation/00_create_database.sql
```
- This command must be executed while connected to an existing database, such as postgres.
- Outside an explicit transaction.
- With a PostgreSQL role having the CREATEDB privilege or superuser privileges.

Verify that the command succeeds before proceeding to the nextone.
#### Output Example
![alt text](../docs/images/installation/image-6.png)
![alt text](../docs/images/installation/image-7.png)
## 2- Create all schemas:
```
psql -U postgres -d airbnb_db -f installation/01_create_schema.sql
```
Verify that the command succeeds before proceeding to the nextone.

#### Output Example
![alt text](../docs/images/installation/image-1.png)
![alt text](../docs/images/installation/image-8.png)

## 3- Seed the database:
```
psql -U postgres -d airbnb_db -f installation/02_seed_database.sql
```
Verify that the command succeeds before proceeding to the nextone.

#### Output Example
![alt text](../docs/images/installation/image-2.png)

#### Important
The tests files uses the Records Ids. I learned this the bad way, in my developing environment, I ran sometimes wrong Insertions SQL statements which I had to ROLLBACK.
I learned a PostgreSQL concept: **"non-transactional sequence allocation".**
In PostgreSQL sequence increments are not rolled back when a transaction fails. This can result in sequence gaps.
I handled this correctly in my seeding files using "n" column.
BUT in my Tests I used harcoded IDs hehehe.
When I ran my seeding files in a new Database, the IDs were sequential, nevertheless, some of my tests were still referencing to the older non-sequential IDs of my previous system with different data.
To fix this I updated the failing Tests with new IDs assumming they are created sequentialy from scratch using these commands. Pufff
**LESSON LEARNED**

Please, while running the command to Seed the database, make sure none of those fail (they shouldn't).
They are wrapped in a TRANSACTION BLOCK, therefore, provided an error, the transaction will be rolled back and no data will be inserted,
however, the ID sequence allocation could have drifted from 1, if you rerun the seeding command the IDs could estart anywere away from 1.

To solve this Truncate the given table and restart the identity, or if multiple tables are afected
better drop the schema and rerun create all schemas command.
```
TRUNCATE TABLE table_name RESTART IDENTITY CASCADE;
-- OR
DROP SCHEMA public CASCADE;
CREATE SCHEMA public;
```
Of course this only matters if you want to see the tests running smoothly , if not, IDs sequence shouldn't matter.
  
## 4- Run Tests:
```
psql -U postgres -d airbnb_db -f installation/03_run_tests.sql
```
To verify that all the test passed, the PowerShell output should reach the last test 031_social_connection.sql, because if any exception is Raised and not caught the line `\set ON_ERROR_STOP on` in `03_run_test.sql` file should stop further execution.

#### Output Example
![alt text](../docs/images/installation/image-3.png)
![alt text](../docs/images/installation/image-4.png)
