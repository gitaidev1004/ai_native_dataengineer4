-- BigQuery: 지난 30일 사용자별 스캔량과 예상 비용
--   (실행하지 않고 읽는 자료. 단가는 리전·시점에 따라 다르다.)

SELECT
    user_email,
    COUNT(*)                                         AS query_count,
    ROUND(SUM(total_bytes_billed) / POW(1024, 4), 2) AS tb_billed,
    ROUND(SUM(total_bytes_billed) / POW(1024, 4) * 6.25, 2) AS usd_est,
    ROUND(AVG(total_slot_ms) / 1000, 1)              AS avg_slot_sec
  FROM `region-asia-northeast3`.INFORMATION_SCHEMA.JOBS_BY_PROJECT
 WHERE creation_time >= TIMESTAMP_SUB(CURRENT_TIMESTAMP(),
                                      INTERVAL 30 DAY)
   AND job_type = 'QUERY'
   AND state = 'DONE'
 GROUP BY user_email
 ORDER BY tb_billed DESC
 LIMIT 20;
