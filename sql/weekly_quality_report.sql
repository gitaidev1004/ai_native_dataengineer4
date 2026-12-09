-- 주간 품질 요약 리포트
WITH weekly AS (
    SELECT date_trunc('week', run_date)::date AS week_start,
           count(DISTINCT run_date)           AS days,
           count(*) FILTER (WHERE status = 'passed')  AS passed,
           count(*) FILTER (WHERE status = 'failed')  AS failed,
           count(*) FILTER (WHERE status = 'skipped') AS skipped
      FROM ops.quality_result
     GROUP BY 1
),
runs AS (
    SELECT date_trunc('week', run_date)::date AS week_start,
           count(*)                                       AS total,
           count(*) FILTER (WHERE status LIKE 'success%') AS ok,
           round(avg(duration_sec), 1)                    AS avg_sec
      FROM ops.pipeline_run
     GROUP BY 1
)
SELECT w.week_start,
       r.total                                   AS runs,
       r.ok                                      AS success,
       r.avg_sec,
       w.passed, w.failed, w.skipped,
       round(w.passed * 100.0
             / nullif(w.passed + w.failed, 0), 2) AS quality_pct
  FROM weekly w
  JOIN runs   r ON w.week_start = r.week_start
 ORDER BY w.week_start DESC
 LIMIT 8;
