-- 월 단위 범위 파티션 테이블을 만든다
CREATE TABLE perf.orders_part (
    order_id    bigint,
    customer_id integer,
    product_id  integer,
    ordered_at  timestamp   NOT NULL,
    quantity    smallint,
    amount      integer,
    status      varchar(12),
    channel     varchar(10)
) PARTITION BY RANGE (ordered_at);

-- 30개월치 파티션을 반복문으로 만든다
DO $$
DECLARE d date := DATE '2024-01-01';
BEGIN
  WHILE d < DATE '2026-07-01' LOOP
    EXECUTE format(
      'CREATE TABLE perf.orders_p%s PARTITION OF perf.orders_part
         FOR VALUES FROM (%L) TO (%L)',
      to_char(d, 'YYYYMM'), d, d + interval '1 month');
    d := d + interval '1 month';
  END LOOP;
END $$;

-- 데이터를 옮긴다
INSERT INTO perf.orders_part SELECT * FROM perf.orders;
VACUUM ANALYZE perf.orders_part;
