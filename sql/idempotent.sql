-- 멱등하지 않은 적재 (재실행하면 중복된다)
INSERT INTO marts.daily_sales
SELECT order_date, sum(amount) FROM fct_orders
 WHERE order_date = '2026-06-15'
 GROUP BY 1;

-- 멱등한 적재 (몇 번 돌려도 결과가 같다)
BEGIN;
DELETE FROM marts.daily_sales WHERE order_date = '2026-06-15';
INSERT INTO marts.daily_sales
SELECT order_date, sum(amount) FROM fct_orders
 WHERE order_date = '2026-06-15'
 GROUP BY 1;
COMMIT;

-- 또는 MERGE 로 한 번에
MERGE INTO marts.daily_sales AS t
USING (SELECT order_date, sum(amount) AS amt FROM fct_orders
        WHERE order_date = '2026-06-15' GROUP BY 1) AS s
   ON t.order_date = s.order_date
WHEN MATCHED     THEN UPDATE SET amount = s.amt
WHEN NOT MATCHED THEN INSERT (order_date, amount)
                      VALUES (s.order_date, s.amt);
