SELECT relname                                        AS table_name,
       to_char(n_live_tup, 'FM999,999,999')           AS rows,
       pg_size_pretty(pg_total_relation_size(relid))  AS total_size,
       pg_size_pretty(pg_relation_size(relid))        AS table_size,
       pg_size_pretty(pg_indexes_size(relid))         AS index_size
  FROM pg_stat_user_tables
 WHERE schemaname = 'perf'
 ORDER BY pg_total_relation_size(relid) DESC;
