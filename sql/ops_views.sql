-- 운영 지표를 한 번에 보기 위한 통합 뷰
CREATE OR REPLACE VIEW ops.v_daily_health AS
WITH run AS (
    SELECT run_date,
           max(status)                 AS run_status,
           max(duration_sec)           AS duration_sec,
           max(retry_count)            AS retry_count
      FROM ops.pipeline_run
     GROUP BY 1
),
qual AS (
    SELECT run_date,
           count(*) FILTER (WHERE status = 'passed')  AS passed,
           count(*) FILTER (WHERE status = 'failed')  AS failed,
           count(*) FILTER (WHERE status = 'skipped') AS skipped
      FROM ops.quality_result
     GROUP BY 1
),
fresh AS (
    SELECT run_date,
           count(*)                          AS checks,
           count(*) FILTER (WHERE is_met)    AS met
      FROM ops.freshness_check
     GROUP BY 1
)
SELECT r.run_date,
       r.run_status,
       r.duration_sec,
       r.retry_count,
       q.passed, q.failed, q.skipped,
       round(q.passed * 100.0
             / nullif(q.passed + q.failed, 0), 2)  AS quality_pct,
       f.met, f.checks,
       round(f.met * 100.0 / nullif(f.checks, 0), 2) AS freshness_pct
  FROM run r
  LEFT JOIN qual  q ON r.run_date = q.run_date
  LEFT JOIN fresh f ON r.run_date = f.run_date;
