
## Run these commmands in POWERSHELL

The `-f` arguments uses relative paths, therefore first navigate to the repository root.
```
cd "C:\Users\<your user name>\airbnb-database-germany-university"
```
Use the path to where the repository was cloned.
You will need your Postgres user Password in hand.
 
### Idependently run this command to create the aribnb_db
- This command must be executed while connected to an existing database, such as postgres.
- Outside an explicit transaction.
- With a PostgreSQL role haivng the CREATEDB privilege or superuser privileges.
```
psql -U postgres -d postgres -f installation/00_create_database.sql
```
Verify that the command succeds before proceeding to the nextone.
  

## Then Execute the remaining scripts:  
### Create all schemas:
```
psql -U postgres -d airbnb_db -f installation/01_create_schema.sql
```
Verify that the command succeds before proceeding to the nextone.
  
### Seed the database:
```
psql -U postgres -d airbnb_db -f installation/02_seed_database.sql
```
Verify that the command succeds before proceeding to the nextone.
#### Important
The tests files uses the Records Ids. I learned this the bad way, in my developing environment, I ran sometimes wrong Insertions SQL statements which I had to ROLLBACK.
There is a PostgreSQL concept **"non-transactional sequence allocation".**
In PostgreSQL sequence increments are not rolled back when a transaction fails. This can result in sequence gaps.
I handled this correctly in my seeding files using "n" column.
BUT in my Tests I used harcoded IDs hehehe.
When I ran my seeding files in a new Database, the IDs were sequential, but some of my tests were refering to the older non-sequential IDs of my previous system with different information.
To fix this I updated the failing Tests with new IDs assumming they are created sequentialy from scratch using these commands.
**LESSON LEARNED** puff

Please, while running the command to Seed the database, make sure that none of those fails (they shouldn't).
They are wrapped in a TRANSACTION BLOCK therefore, provided an error, the transaction will be rolled back and any data will be inserted
however the ID sequence allocation could have drifted from 1, if you rerun the seeding command the IDs could estart anywere away from 1.

To solve this Truncate the given table and restart the identity, or if multiple tables are afected
better drop the schema and rerun createSchema command.
```
TRUNCATE TABLE table_name RESTART IDENTITY CASCADE;
-- OR
DROP SCHEMA public CASCADE;
CREATE SCHEMA public;
```
Of course this only matters if you want to run the tests, if not, IDs sequence shouldn't matter.
  
### Run the tests:
```
psql -U postgres -d airbnb_db -f installation/03_run_tests.sql
```
Verify that the command succeds.



Output Example
![alt text](image-1.png)