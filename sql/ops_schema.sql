DROP SCHEMA IF EXISTS ops CASCADE;
CREATE SCHEMA ops;
SET search_path TO ops;

-- 파이프라인 실행 이력
CREATE TABLE pipeline_run (
    run_id        bigserial PRIMARY KEY,
    dag_id        varchar(50)  NOT NULL,
    run_date      date         NOT NULL,
    started_at    timestamp    NOT NULL,
    finished_at   timestamp,
    status        varchar(16)  NOT NULL,
    duration_sec  numeric(10,1),
    retry_count   smallint     NOT NULL DEFAULT 0,
    error_message text,
    UNIQUE (dag_id, run_date)
);

-- 데이터 품질 검사 결과
CREATE TABLE quality_result (
    result_id    bigserial PRIMARY KEY,
    run_date     date        NOT NULL,
    model_name   varchar(60) NOT NULL,
    test_name    varchar(80) NOT NULL,
    dimension    varchar(20) NOT NULL,
    status       varchar(10) NOT NULL,
    failed_rows  integer     NOT NULL DEFAULT 0,
    checked_at   timestamp   NOT NULL
);

-- 데이터 신선도
CREATE TABLE freshness_check (
    check_id      bigserial PRIMARY KEY,
    run_date      date        NOT NULL,
    model_name    varchar(60) NOT NULL,
    last_loaded_at timestamp  NOT NULL,
    sla_time      time        NOT NULL,
    is_met        boolean     NOT NULL
);

-- SLO 정의
CREATE TABLE slo_definition (
    slo_id       serial PRIMARY KEY,
    slo_name     varchar(50) NOT NULL,
    sli_type     varchar(20) NOT NULL,
    target_pct   numeric(5,2) NOT NULL,
    window_days  smallint     NOT NULL,
    description  text
);

INSERT INTO slo_definition (slo_name, sli_type, target_pct, window_days, description) VALUES
 ('파이프라인 성공률', 'availability', 95.00, 30, '일일 ELT가 성공으로 끝난 날의 비율'),
 ('데이터 신선도',   'freshness',    99.00, 30, '08:00까지 전일 데이터가 반영된 날의 비율'),
 ('품질 테스트 통과율','quality',     99.50, 30, '전체 테스트 중 통과한 비율');

-- 90일치 실행 이력 (난수 없음: 결정적으로 생성)
INSERT INTO pipeline_run (dag_id, run_date, started_at, finished_at, status, duration_sec, retry_count, error_message)
SELECT 'elt_daily',
       d,
       d + time '06:00:00',
       d + time '06:00:00' + ((CASE WHEN n % 29 = 0 THEN 540 ELSE 230 + (n*37)%90 END) || ' seconds')::interval,
       CASE WHEN n % 29 = 0 THEN 'failed'
            WHEN n % 17 = 0 THEN 'success_retry'
            ELSE 'success' END,
       CASE WHEN n % 29 = 0 THEN 540 ELSE 230 + (n*37)%90 END,
       CASE WHEN n % 29 = 0 THEN 3 WHEN n % 17 = 0 THEN 1 ELSE 0 END,
       CASE WHEN n % 29 = 0 THEN '원천 테이블 shop.orders 적재 지연 (3회 재시도 실패)' END
  FROM (SELECT d, row_number() OVER (ORDER BY d) AS n
          FROM generate_series(DATE '2026-04-02', DATE '2026-06-30', INTERVAL '1 day') AS d) t;

-- 신선도 점검 (실패한 날과 재시도한 날은 늦게 도착)
INSERT INTO freshness_check (run_date, model_name, last_loaded_at, sla_time, is_met)
SELECT r.run_date, m.model_name,
       r.finished_at + interval '2 minutes',
       time '08:00:00',
       (r.finished_at + interval '2 minutes')::time < time '08:00:00'
             AND r.status <> 'failed'
  FROM pipeline_run r
 CROSS JOIN (VALUES ('mart_monthly_kpi'), ('mart_daily_sales'),
                    ('fct_orders')) AS m(model_name);

-- 품질 테스트 결과 (하루 84건)
INSERT INTO quality_result (run_date, model_name, test_name, dimension, status, failed_rows, checked_at)
SELECT r.run_date,
       t.model_name,
       t.test_name,
       t.dimension,
       CASE WHEN r.status = 'failed' THEN 'skipped'
            WHEN (extract(doy FROM r.run_date)::int + t.idx) % 211 = 0 THEN 'failed'
            ELSE 'passed' END,
       CASE WHEN r.status <> 'failed'
             AND (extract(doy FROM r.run_date)::int + t.idx) % 211 = 0
            THEN ((extract(doy FROM r.run_date)::int * 7 + t.idx) % 40) + 1
            ELSE 0 END,
       r.finished_at
  FROM pipeline_run r
 CROSS JOIN (
   SELECT i AS idx,
          (ARRAY['stg_shop__orders','stg_shop__customers','fct_orders',
                 'fct_order_items','dim_customer','dim_product',
                 'mart_monthly_kpi','mart_daily_sales','mart_customer_rfm',
                 'mart_product_performance','mart_funnel_daily','dim_date'])[(i % 12) + 1] AS model_name,
          (ARRAY['not_null','unique','relationships','accepted_values',
                 'positive_value','assert_reconciliation'])[(i % 6) + 1]
            || '_' || i AS test_name,
          (ARRAY['정확성','완전성','일관성','유효성','유일성','적시성'])[(i % 6) + 1] AS dimension
     FROM generate_series(1, 84) AS i
 ) t;
