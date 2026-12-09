AI 네이티브 데이터 모델 설계 및 운영 엔지니어
VOL.4  클라우드 DW 및 데이터 신뢰성 운영 - 실습 소스

[구성]
  sql/              실습 스키마 생성 스크립트
                      perf_seed.sql   성능 실습용 500만 행 데이터 (2~3장)
                      ops_schema.sql  운영 메타데이터와 90일 이력 (5~6장)
  bench.py          쿼리 실행 시간 측정 도구 (2장)
  airflow/
    dags/           Airflow DAG (4~6장)
    tests/          DAG 규칙 검사 테스트
  scripts/          알림, 결과 적재 스크립트 (5~6장)
  docker-compose.yml  Airflow 실행 환경 (4장)
  부록/              부록 A~C 풀이 SQL

[실행 환경]
  Windows 10/11 + PostgreSQL 16.x + Python 3.13.x
  Airflow 실습에는 Docker Desktop 필요
  실습 폴더: D:\analytics

[준비 순서 - 2~3장 (성능)]
  1) psql -U postgres -d shopdb -f sql/perf_seed.sql      (20초~3분)
  2) psql -U postgres -d shopdb -c "VACUUM ANALYZE perf.orders"
  3) python bench.py                                      (측정 시작)
  * perf 스키마는 약 500MB를 사용한다. 실습 후
    DROP SCHEMA perf CASCADE; 로 정리하기 바란다.

[준비 순서 - 5~6장 (운영)]
  1) psql -U postgres -d shopdb -f sql/ops_schema.sql
  2) psql -U postgres -d shopdb -f sql/ops_views.sql
  3) psql -U postgres -d shopdb -c "SELECT * FROM ops.v_slo_status"

[준비 순서 - 4장 (Airflow)]
  1) Docker Desktop 설치 후 실행
  2) cd airflow
  3) mkdir logs
  4) docker compose up -d
  5) 브라우저에서 localhost:8080  (admin / admin)
  6) 종료: docker compose down

[중요]
  * perf_seed.sql 과 ops_schema.sql 은 난수를 전혀 쓰지 않는다.
    누가 언제 실행해도 교재와 같은 데이터가 만들어진다.
  * 2장의 실행 시간은 PC 성능에 따라 다르다. 절대 시간이 아니라
    개선 전후의 '배수'를 비교하기 바란다.
  * Airflow 콘솔 화면은 교재에 '실행 예시'로 표시했다. DAG 코드 자체는
    그대로 동작하는 완전한 코드이다.
