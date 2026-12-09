-- 타임 트래블: 과거 시점의 데이터를 조회한다 (읽는 자료)

-- BigQuery: 1시간 전 상태
SELECT COUNT(*)
  FROM `project.analytics.fct_orders`
       FOR SYSTEM_TIME AS OF TIMESTAMP_SUB(CURRENT_TIMESTAMP(),
                                           INTERVAL 1 HOUR);

-- Snowflake: 1시간 전 상태
SELECT COUNT(*)
  FROM analytics.fct_orders AT(OFFSET => -3600);

-- Snowflake: 잘못된 배치 이전 상태로 테이블을 되돌린다
CREATE OR REPLACE TABLE analytics.fct_orders AS
SELECT * FROM analytics.fct_orders AT(OFFSET => -3600);
