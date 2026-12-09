-- 쿼리를 바꿀 수 없다면 표현식에 인덱스를 건다
CREATE INDEX idx_orders_day
    ON perf.orders((date_trunc('day', ordered_at)));

-- 대소문자 구분 없는 검색에도 쓴다
CREATE INDEX idx_customers_email_lower
    ON perf.customers((lower(name)));

ANALYZE perf.orders;
ANALYZE perf.customers;
