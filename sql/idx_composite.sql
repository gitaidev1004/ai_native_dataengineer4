-- 상태를 앞에, 날짜를 뒤에 둔 복합 인덱스
CREATE INDEX idx_orders_status_date ON perf.orders(status, ordered_at);
ANALYZE perf.orders;
