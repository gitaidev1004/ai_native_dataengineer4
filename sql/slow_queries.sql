-- pg_stat_statements 확장을 켜야 한다
--   postgresql.conf 에 아래를 추가하고 재시작
--     shared_preload_libraries = 'pg_stat_statements'
CREATE EXTENSION IF NOT EXISTS pg_stat_statements;

-- 총 소요 시간이 큰 순서 (튜닝 우선순위)
SELECT substr(query, 1, 60)                AS query,
       calls,
       round(total_exec_time)              AS total_ms,
       round(mean_exec_time, 2)            AS mean_ms,
       round(max_exec_time, 2)             AS max_ms,
       rows
  FROM pg_stat_statements
 ORDER BY total_exec_time DESC
 LIMIT 10;

-- 통계 초기화 (측정 시작점을 맞출 때)
SELECT pg_stat_statements_reset();
