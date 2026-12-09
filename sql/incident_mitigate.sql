-- (1) 영향 받은 테이블에 경고 표시를 남긴다
CREATE TABLE IF NOT EXISTS ops.data_incident (
    incident_id  serial      PRIMARY KEY,
    model_name   varchar(60) NOT NULL,
    severity     varchar(10) NOT NULL,       -- P1 / P2 / P3
    detected_at  timestamp   NOT NULL,
    resolved_at  timestamp,
    affected_from date,
    affected_to   date,
    summary      text        NOT NULL,
    cause        text,
    action       text
);

INSERT INTO ops.data_incident
    (model_name, severity, detected_at, affected_from, affected_to,
     summary)
VALUES
    ('mart_monthly_kpi', 'P1', '2026-06-27 08:05',
     '2026-06-27', '2026-06-27',
     '원천 적재 지연으로 6/27 데이터 누락. 월 누계가 과소 집계됨.');

-- (2) BI 도구가 참조하는 상태 뷰
CREATE OR REPLACE VIEW ops.v_model_health AS
SELECT m.model_name,
       CASE WHEN i.incident_id IS NULL THEN '정상' ELSE '주의' END
           AS health,
       i.severity,
       i.summary
  FROM (SELECT DISTINCT model_name FROM ops.freshness_check) m
  LEFT JOIN ops.data_incident i
    ON i.model_name = m.model_name AND i.resolved_at IS NULL;
