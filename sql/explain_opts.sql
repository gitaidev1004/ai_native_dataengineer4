-- 자주 쓰는 EXPLAIN 옵션 조합

-- (1) 계획만 (실행하지 않음)
EXPLAIN SELECT count(*) FROM orders WHERE customer_id = 50000;

-- (2) 실제 실행 시간까지
EXPLAIN (ANALYZE) SELECT count(*) FROM orders WHERE customer_id = 50000;

-- (3) 비용 추정치를 빼고 깔끔하게 (교재에서 주로 쓰는 형태)
EXPLAIN (ANALYZE, COSTS OFF)
SELECT count(*) FROM orders WHERE customer_id = 50000;

-- (4) 읽은 블록 수까지 (I/O 분석용)
EXPLAIN (ANALYZE, BUFFERS, COSTS OFF)
SELECT count(*) FROM orders WHERE customer_id = 50000;

-- (5) 쓰기 쿼리를 안전하게 분석하는 법
BEGIN;
EXPLAIN (ANALYZE) UPDATE orders SET amount = amount + 1
 WHERE order_id = 1;
ROLLBACK;
