-- 조용한 실패를 막는 가장 단순한 테스트
-- 일별 매출 모델이 비정상적으로 적으면 실패시킨다

select
    '{{ var("run_date") }}'::date as run_date,
    count(*)                      as actual_rows,
    100                           as min_expected
from {{ ref('mart_daily_sales') }}
having count(*) < 100
