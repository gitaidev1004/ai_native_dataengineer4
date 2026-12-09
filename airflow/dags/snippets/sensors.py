from datetime import timedelta

from airflow.providers.common.sql.sensors.sql import SqlSensor
from airflow.sensors.filesystem import FileSensor

# (1) 원천 테이블에 오늘치 데이터가 들어올 때까지 기다린다
wait_source = SqlSensor(
    task_id='wait_for_source',
    conn_id='shopdb',
    sql="""
        SELECT count(*) > 0
          FROM shop.orders
         WHERE ordered_at::date = '{{ ds }}'
    """,
    poke_interval=300,                    # 5분마다 확인
    timeout=60 * 60 * 3,                  # 최대 3시간 대기
    mode='reschedule',                    # 대기 중 슬롯을 놓아 준다
    soft_fail=False,                      # 시간 초과 시 실패 처리
)

# (2) 파일이 도착할 때까지 기다린다
wait_file = FileSensor(
    task_id='wait_for_file',
    filepath='/data/incoming/orders_{{ ds_nodash }}.csv',
    fs_conn_id='fs_default',
    poke_interval=60,
    timeout=60 * 60 * 2,
    mode='reschedule',
)
