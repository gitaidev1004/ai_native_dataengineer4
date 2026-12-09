-- BigQuery: 파티션과 클러스터링 (실행하지 않고 읽는 자료)

CREATE TABLE analytics.fct_orders
PARTITION BY DATE(ordered_at)              -- 날짜로 파티션
CLUSTER BY customer_id, status             -- 그 안에서 정렬
AS
SELECT * FROM raw.orders;

-- 좋은 쿼리: 파티션 컬럼을 WHERE 에 쓴다 → 하루치만 스캔
SELECT customer_id, SUM(amount)
  FROM analytics.fct_orders
 WHERE DATE(ordered_at) = '2026-06-15'
   AND status = 'COMPLETED'
 GROUP BY customer_id;

-- 나쁜 쿼리: 파티션 컬럼이 없다 → 전체 스캔 (비용 폭증)
SELECT customer_id, SUM(amount)
  FROM analytics.fct_orders
 WHERE status = 'COMPLETED'
 GROUP BY customer_id;

-- 실행 전 스캔량을 미리 확인한다
--   bq query --dry_run --use_legacy_sql=false "SELECT ..."
