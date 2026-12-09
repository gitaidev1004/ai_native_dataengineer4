-- 한 번도 쓰이지 않은 인덱스를 찾는다
SELECT schemaname,
       relname                                      AS table_name,
       indexrelname                                 AS index_name,
       idx_scan                                     AS scans,
       pg_size_pretty(pg_relation_size(indexrelid)) AS size
  FROM pg_stat_user_indexes
 WHERE idx_scan = 0
   AND indexrelname NOT LIKE '%_pkey'
 ORDER BY pg_relation_size(indexrelid) DESC;
