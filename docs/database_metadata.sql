-- Queries to get the metadata requested.

-- Number of tables.
SELECT COUNT(*) AS total_tables
FROM information_schema.tables
WHERE table_schema = 'public'
AND table_type = 'BASE TABLE';

-- Number of entries per table
SELECT
    relname AS table_name,
    n_live_tup AS estimated_entries
FROM pg_stat_user_tables
ORDER BY relname;

-- Total database size.
SELECT
    current_database() AS database_name,
    pg_size_pretty(
        pg_database_size(current_database())
    ) AS database_size;

-- Individual table sizes.
SELECT
    relname AS table_name,
    pg_size_pretty(
        pg_total_relation_size(relid)
    ) AS total_size
FROM pg_stat_user_tables
ORDER BY pg_total_relation_size(relid) DESC;