{% test volume_anomaly(model, date_column, lookback_days=30,
                        z_threshold=3.0) %}

-- 최근 lookback_days 의 일별 행 수로 평균과 표준편차를 구하고,
-- 어제 행 수가 z_threshold 를 벗어나면 실패시킨다.

with daily as (

    select {{ date_column }}::date as d, count(*) as n
    from {{ model }}
    group by 1

),

baseline as (

    select avg(n) as mean_n, stddev_pop(n) as sd_n
    from daily
    where d between current_date - {{ lookback_days }} - 1
                and current_date - 2

),

target as (

    select n from daily where d = current_date - 1

)

select
    t.n                                             as actual_rows,
    round(b.mean_n)                                 as expected_rows,
    round((t.n - b.mean_n) / nullif(b.sd_n, 0), 2)  as z_score
from target t
cross join baseline b
where abs((t.n - b.mean_n) / nullif(b.sd_n, 0)) > {{ z_threshold }}

{% endtest %}
