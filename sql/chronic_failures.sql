-- 최근 30일 동안 자주 실패한 테스트를 찾는다
SELECT model_name,
       test_name,
       dimension,
       count(*)                                 AS fail_days,
       round(avg(failed_rows))                  AS avg_failed_rows,
       max(failed_rows)                         AS max_failed_rows,
       min(run_date)                            AS first_seen,
       max(run_date)                            AS last_seen
  FROM ops.quality_result
 WHERE status = 'failed'
   AND run_date > DATE '2026-06-30' - 30
 GROUP BY 1, 2, 3
HAVING count(*) >= 2
 ORDER BY fail_days DESC, avg_failed_rows DESC;
