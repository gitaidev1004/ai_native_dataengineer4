-- 병렬 작업자 수를 조정해 효과를 본다
SET max_parallel_workers_per_gather = 0;   -- 병렬 끄기
EXPLAIN (ANALYZE, COSTS OFF)
SELECT status, count(*) FROM perf.orders GROUP BY status;

SET max_parallel_workers_per_gather = 4;   -- 병렬 켜기
EXPLAIN (ANALYZE, COSTS OFF)
SELECT status, count(*) FROM perf.orders GROUP BY status;

RESET max_parallel_workers_per_gather;
