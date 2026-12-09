SELECT model_name,
       count(*)                                     AS checks,
       count(*) FILTER (WHERE is_met)               AS met,
       round(count(*) FILTER (WHERE is_met)
             * 100.0 / count(*), 2)                 AS sli_pct,
       99.00                                        AS target_pct,
       CASE WHEN count(*) FILTER (WHERE is_met) * 100.0 / count(*)
                 >= 99 THEN '충족' ELSE '미달' END  AS verdict
  FROM ops.freshness_check
 WHERE run_date > DATE '2026-06-30' - 30
 GROUP BY model_name
 ORDER BY sli_pct ASC;
