-- SLO 정의를 테이블로 관리한다
CREATE TABLE ops.slo_definition (
    slo_id       serial       PRIMARY KEY,
    slo_name     varchar(50)  NOT NULL,
    sli_type     varchar(20)  NOT NULL,
    target_pct   numeric(5,2) NOT NULL,
    window_days  smallint     NOT NULL,
    description  text
);

INSERT INTO ops.slo_definition
    (slo_name, sli_type, target_pct, window_days, description)
VALUES
 ('파이프라인 성공률', 'availability', 95.00, 30,
  '일일 ELT가 성공으로 끝난 날의 비율'),
 ('데이터 신선도', 'freshness', 99.00, 30,
  '08:00까지 전일 데이터가 반영된 날의 비율'),
 ('품질 테스트 통과율', 'quality', 99.50, 30,
  '실행된 테스트 중 통과한 비율');
