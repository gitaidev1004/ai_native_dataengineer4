WITH s AS (
    SELECT count(*)                                       AS n,
           count(*) FILTER (WHERE status LIKE 'success%') AS ok
      FROM ops.pipeline_run
     WHERE run_date > DATE '2026-06-30' - 30
)
SELECT n                                   AS window_days,
       n - ok                              AS failures,
       round(n * (1 - 0.95), 2)            AS budget_days,
       round((n - ok) / (n * (1 - 0.95)) * 100, 1) AS budget_used_pct
  FROM s;
