-- 고객 번호로 조회하는 일이 잦으므로 인덱스를 만든다
CREATE INDEX idx_orders_customer ON perf.orders(customer_id);

-- 인덱스를 만든 뒤에는 통계를 갱신한다
VACUUM ANALYZE perf.orders;
