# 날짜 변수를 쓰는 전형적인 패턴

# (1) SQL 안에서
SQL = """
    DELETE FROM marts.daily_sales WHERE order_date = '{{ ds }}';
    INSERT INTO marts.daily_sales
    SELECT order_date, sum(amount)
      FROM analytics_marts.fct_orders
     WHERE order_date = '{{ ds }}'
     GROUP BY 1;
"""

# (2) 파이썬 함수 안에서
def process(**context):
    ds = context['ds']                       # '2026-06-15'
    start = context['data_interval_start']   # datetime 객체
    end = context['data_interval_end']
    print(f'{start} ~ {end} 구간을 처리합니다')

# (3) 파일 경로에
PATH = 's3://bucket/orders/dt={{ ds }}/part-*.parquet'
