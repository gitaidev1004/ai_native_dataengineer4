-- 조회 패턴:
--   WHERE channel = ? AND status = 'COMPLETED'
--     AND ordered_at BETWEEN ? AND ?

-- 등호 조건을 앞에, 범위 조건을 뒤에 둔다.
-- 등호 조건끼리는 선택도가 좋은(더 많이 걸러지는) 것을 앞에 둔다.
--   channel: 3종 → 1/3 로 걸러진다 (WEB 25%, APP 50%, MOBILE 25%)
--   status : 3종 → COMPLETED 는 90%라 거의 못 거른다
-- 따라서 channel 을 먼저 둔다.

CREATE INDEX idx_orders_ch_st_dt
    ON perf.orders(channel, status, ordered_at);

ANALYZE perf.orders;

EXPLAIN (ANALYZE, COSTS OFF)
SELECT count(*), sum(amount) FROM perf.orders
 WHERE channel = 'MOBILE'
   AND status  = 'COMPLETED'
   AND ordered_at >= DATE '2026-05-01'
   AND ordered_at <  DATE '2026-06-01';
