-- Snowflake 환경 구성 예시 (실행하지 않고 읽는 자료)

-- 1) 웨어하우스: 용도별로 크기를 다르게 둔다
CREATE WAREHOUSE wh_etl
    WAREHOUSE_SIZE = 'MEDIUM'
    AUTO_SUSPEND   = 60          -- 60초 유휴 시 자동 중지
    AUTO_RESUME    = TRUE        -- 쿼리가 오면 자동 재개
    INITIALLY_SUSPENDED = TRUE;

CREATE WAREHOUSE wh_bi
    WAREHOUSE_SIZE = 'SMALL'
    AUTO_SUSPEND   = 300
    AUTO_RESUME    = TRUE;

-- 2) 데이터베이스와 스키마
CREATE DATABASE analytics_prod;
CREATE SCHEMA analytics_prod.marts;

-- 3) 역할과 권한
CREATE ROLE role_bi;
GRANT USAGE ON WAREHOUSE wh_bi            TO ROLE role_bi;
GRANT USAGE ON DATABASE  analytics_prod   TO ROLE role_bi;
GRANT USAGE ON SCHEMA    analytics_prod.marts TO ROLE role_bi;
GRANT SELECT ON ALL TABLES IN SCHEMA analytics_prod.marts TO ROLE role_bi;
GRANT SELECT ON FUTURE TABLES IN SCHEMA analytics_prod.marts TO ROLE role_bi;

-- 4) 비용 상한
CREATE RESOURCE MONITOR rm_monthly
    WITH CREDIT_QUOTA = 500
    TRIGGERS ON 80 PERCENT DO NOTIFY
             ON 100 PERCENT DO SUSPEND;

ALTER WAREHOUSE wh_etl SET RESOURCE_MONITOR = rm_monthly;
