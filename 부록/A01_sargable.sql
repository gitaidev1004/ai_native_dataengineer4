-- 원인: 컬럼에 함수를 씌워 인덱스를 쓸 수 없다.
-- 개선: 범위 조건으로 바꿔 쓴다.

-- (개선 전)
EXPLAIN (ANALYZE, COSTS OFF)
SELECT count(*) FROM perf.orders
 WHERE to_char(ordered_at, 'YYYY-MM') = '2026-03';

-- (개선 후)
EXPLAIN (ANALYZE, COSTS OFF)
SELECT count(*) FROM perf.orders
 WHERE ordered_at >= DATE '2026-03-01'
   AND ordered_at <  DATE '2026-04-01';
