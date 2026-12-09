-- 취소 주문만 자주 조회한다면, 취소 주문에만 인덱스를 건다
CREATE INDEX idx_orders_cancelled
    ON perf.orders(ordered_at)
 WHERE status = 'CANCELLED';

ANALYZE perf.orders;

-- 크기를 비교해 본다
SELECT pg_size_pretty(pg_relation_size('perf.idx_orders_status_date'))
         AS full_idx,
       pg_size_pretty(pg_relation_size('perf.idx_orders_cancelled'))
         AS partial_idx;
