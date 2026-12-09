-- 운영 메타데이터 스키마
CREATE SCHEMA IF NOT EXISTS ops;
SET search_path TO ops;

-- 데이터 품질 검사 결과
CREATE TABLE quality_result (
    result_id    bigserial   PRIMARY KEY,
    run_date     date        NOT NULL,      -- 처리 대상 날짜
    model_name   varchar(60) NOT NULL,      -- 검사 대상 모델
    test_name    varchar(80) NOT NULL,      -- 테스트 이름
    dimension    varchar(20) NOT NULL,      -- 품질 축
    status       varchar(10) NOT NULL,      -- passed/failed/skipped
    failed_rows  integer     NOT NULL DEFAULT 0,
    checked_at   timestamp   NOT NULL
);

CREATE INDEX idx_quality_date  ON quality_result(run_date);
CREATE INDEX idx_quality_model ON quality_result(model_name, run_date);

-- 파이프라인 실행 이력
CREATE TABLE pipeline_run (
    run_id        bigserial   PRIMARY KEY,
    dag_id        varchar(50) NOT NULL,
    run_date      date        NOT NULL,
    started_at    timestamp   NOT NULL,
    finished_at   timestamp,
    status        varchar(16) NOT NULL,     -- success/success_retry/failed
    duration_sec  numeric(10,1),
    retry_count   smallint    NOT NULL DEFAULT 0,
    error_message text,
    UNIQUE (dag_id, run_date)
);

-- 데이터 신선도 점검
CREATE TABLE freshness_check (
    check_id       bigserial   PRIMARY KEY,
    run_date       date        NOT NULL,
    model_name     varchar(60) NOT NULL,
    last_loaded_at timestamp   NOT NULL,
    sla_time       time        NOT NULL,
    is_met         boolean     NOT NULL
);
