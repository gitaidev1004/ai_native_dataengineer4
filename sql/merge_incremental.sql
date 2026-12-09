-- MERGE 로 증분 반영하기 (PostgreSQL 15+ 에서 실행 가능)
--   staging 에 새로 들어온 데이터를 target 에 반영한다.
--   같은 키가 있으면 갱신, 없으면 삽입한다.

MERGE INTO perf.orders AS t
USING stg_orders_incr AS s
   ON t.order_id = s.order_id

WHEN MATCHED AND (t.status <> s.status OR t.amount <> s.amount) THEN
    UPDATE SET status = s.status,
               amount = s.amount

WHEN NOT MATCHED THEN
    INSERT (order_id, customer_id, product_id, ordered_at,
            quantity, amount, status, channel)
    VALUES (s.order_id, s.customer_id, s.product_id, s.ordered_at,
            s.quantity, s.amount, s.status, s.channel);
