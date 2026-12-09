-- NULL이 섞인 NOT IN 의 함정
--   NOT IN (1, 2, NULL) 은 "1도 아니고 2도 아니고 NULL도 아니다"인데,
--   "NULL이 아니다"는 참도 거짓도 아닌 UNKNOWN 이므로
--   전체 조건이 결코 참이 되지 않는다.

SELECT count(*) FROM perf.customers
 WHERE customer_id NOT IN (SELECT product_id FROM perf.orders);
-- product_id 에 NULL이 없으므로 정상 동작한다

-- 만약 서브쿼리 컬럼이 NULL 가능이라면 반드시 걸러 준다
SELECT count(*) FROM perf.customers
 WHERE customer_id NOT IN (
       SELECT product_id FROM perf.orders WHERE product_id IS NOT NULL);

-- 또는 처음부터 NOT EXISTS 를 쓴다 (NULL에 안전하다)
SELECT count(*) FROM perf.customers c
 WHERE NOT EXISTS (
       SELECT 1 FROM perf.orders o WHERE o.product_id = c.customer_id);
