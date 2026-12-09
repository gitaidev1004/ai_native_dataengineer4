CREATE OR REPLACE VIEW ops.v_slo_status AS
WITH base AS (
    SELECT DATE '2026-06-30' AS as_of       -- 운영에서는 CURRENT_DATE
),
availability AS (
    SELECT 'availability' AS sli_type,
           round(count(*) FILTER (WHERE status LIKE 'success%')
                 * 100.0 / nullif(count(*), 0), 2) AS sli_pct,
           count(*)                                AS sample_n,
           count(*) - count(*) FILTER (WHERE status LIKE 'success%')
                                                   AS bad_n
      FROM ops.pipeline_run, base
     WHERE run_date > base.as_of - 30
),
freshness AS (
    SELECT 'freshness',
           round(count(*) FILTER (WHERE is_met)
                 * 100.0 / nullif(count(*), 0), 2),
           count(*),
           count(*) - count(*) FILTER (WHERE is_met)
      FROM ops.freshness_check, base
     WHERE run_date > base.as_of - 30
),
quality AS (
    SELECT 'quality',
           round(count(*) FILTER (WHERE status = 'passed')
                 * 100.0 / nullif(count(*), 0), 2),
           count(*),
           count(*) FILTER (WHERE status = 'failed')
      FROM ops.quality_result, base
     WHERE run_date > base.as_of - 30
       AND status <> 'skipped'
),
all_sli AS (
    SELECT * FROM availability
    UNION ALL SELECT * FROM freshness
    UNION ALL SELECT * FROM quality
)
SELECT d.slo_name,
       s.sli_type,
       s.sli_pct,
       d.target_pct,
       s.sample_n,
       s.bad_n,
       CASE WHEN s.sli_pct >= d.target_pct THEN '충족' ELSE '미달' END
           AS verdict,
       round(s.bad_n
             / nullif(s.sample_n * (1 - d.target_pct / 100), 0)
             * 100, 1) AS budget_used_pct
  FROM all_sli s
  JOIN ops.slo_definition d ON d.sli_type = s.sli_type
 ORDER BY verdict DESC, d.slo_name;
