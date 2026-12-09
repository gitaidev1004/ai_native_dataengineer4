-- SLO 1: 파이프라인 성공률 (최근 30일)
SELECT count(*)                                       AS total_runs,
       count(*) FILTER (WHERE status LIKE 'success%') AS success_runs,
       round(count(*) FILTER (WHERE status LIKE 'success%')
             * 100.0 / count(*), 2)                   AS sli_pct,
       95.00                                          AS slo_target,
       CASE WHEN count(*) FILTER (WHERE status LIKE 'success%')
                 * 100.0 / count(*) >= 95
            THEN '충족' ELSE '미달' END               AS verdict
  FROM ops.pipeline_run
 WHERE run_date > DATE '2026-06-30' - 30;
