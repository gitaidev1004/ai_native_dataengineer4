-- 역할 기반 권한 설계 (PostgreSQL 기준, 클라우드 DW도 개념은 같다)

-- 1) 역할을 먼저 만든다
CREATE ROLE role_analyst;      -- 분석가: 마트 읽기
CREATE ROLE role_bi;           -- BI 도구: 마트 읽기
CREATE ROLE role_engineer;     -- 엔지니어: 개발 스키마 전체
CREATE ROLE role_pipeline;     -- 자동화: 운영 스키마 쓰기

-- 2) 역할에 권한을 준다
GRANT USAGE  ON SCHEMA marts TO role_analyst, role_bi;
GRANT SELECT ON ALL TABLES IN SCHEMA marts TO role_analyst, role_bi;

GRANT ALL ON SCHEMA analytics_stg, analytics_int, analytics_marts
    TO role_engineer;

GRANT ALL ON SCHEMA stg, int, marts TO role_pipeline;

-- 3) 사람과 서비스 계정에 역할을 부여한다
CREATE USER kim_analyst  WITH PASSWORD '...';
CREATE USER bi_reader    WITH PASSWORD '...';
CREATE USER svc_airflow  WITH PASSWORD '...';

GRANT role_analyst TO kim_analyst;
GRANT role_bi      TO bi_reader;
GRANT role_pipeline TO svc_airflow;

-- 4) 앞으로 만들어질 테이블에도 자동 적용
ALTER DEFAULT PRIVILEGES IN SCHEMA marts
    GRANT SELECT ON TABLES TO role_analyst, role_bi;
