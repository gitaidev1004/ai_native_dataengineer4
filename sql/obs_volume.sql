-- (2) 용량: 행 수가 평소와 크게 다른지 본다
WITH daily AS (
    SELECT order_date, count(*) AS n
      FROM marts.fct_orders
     GROUP BY 1
),
stats AS (
    SELECT avg(n)        AS mean_n,
           stddev_pop(n) AS sd_n
      FROM daily
     WHERE order_date BETWEEN CURRENT_DATE - 31 AND CURRENT_DATE - 2
)
SELECT d.order_date,
       d.n                                        AS today_rows,
       round(s.mean_n)                            AS avg_rows,
       round((d.n - s.mean_n) / nullif(s.sd_n, 0), 2) AS z_score,
       CASE WHEN abs((d.n - s.mean_n) / nullif(s.sd_n, 0)) > 3
            THEN '이상' ELSE '정상' END           AS verdict
  FROM daily d
 CROSS JOIN stats s
 WHERE d.order_date = CURRENT_DATE - 1;
