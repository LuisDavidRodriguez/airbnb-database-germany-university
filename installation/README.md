
## Run these commmands in POWERSHELL

The `-f` arguments uses relative paths, therefore first navigate to the repository root.
```
cd "C:\Users\<your user name>\airbnb-database-germany-university"
```
Use the path to where the repository was cloned.
  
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
  
### Run the tests:
```
psql -U postgres -d airbnb_db -f installation/03_run_tests.sql
```
Verify that the command succeds.