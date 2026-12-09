-- 재시도가 잦은지 확인한다 (숨겨진 문제 찾기)
SELECT to_char(run_date, 'YYYY-MM')              AS ym,
       count(*)                                  AS runs,
       count(*) FILTER (WHERE retry_count > 0)   AS with_retry,
       round(count(*) FILTER (WHERE retry_count > 0)
             * 100.0 / count(*), 1)              AS retry_pct,
       sum(retry_count)                          AS total_retries
  FROM ops.pipeline_run
 GROUP BY 1
 ORDER BY 1;
