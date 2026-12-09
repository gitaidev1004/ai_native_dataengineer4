-- 집계 결과를 테이블처럼 저장해 두는 구체화 뷰
CREATE MATERIALIZED VIEW perf.mv_monthly AS
SELECT date_trunc('month', ordered_at)::date AS m,
       count(*)                              AS c,
       sum(amount)                           AS s
  FROM perf.orders
 WHERE status = 'COMPLETED'
 GROUP BY 1;

-- 동시 갱신을 쓰려면 유니크 인덱스가 반드시 있어야 한다
CREATE UNIQUE INDEX ON perf.mv_monthly(m);

ANALYZE perf.mv_monthly;

-- 갱신: 보통 갱신은 그동안 조회가 막힌다
REFRESH MATERIALIZED VIEW perf.mv_monthly;

-- 동시 갱신: 갱신 중에도 조회할 수 있다 (유니크 인덱스 필요)
REFRESH MATERIALIZED VIEW CONCURRENTLY perf.mv_monthly;
