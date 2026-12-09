"""일일 ELT 파이프라인 — 추출, 적재, 변환, 검증, 알림"""
from datetime import datetime, timedelta

from airflow import DAG
from airflow.operators.bash import BashOperator
from airflow.operators.empty import EmptyOperator
from airflow.operators.python import PythonOperator
from airflow.providers.common.sql.operators.sql import (
    SQLExecuteQueryOperator,
)

DBT_DIR = '/opt/airflow/dbt/shop_analytics'

default_args = {
    'owner': 'data_team',
    'retries': 3,
    'retry_delay': timedelta(minutes=5),
    'retry_exponential_backoff': True,      # 5분 → 10분 → 20분
    'max_retry_delay': timedelta(minutes=30),
    'execution_timeout': timedelta(hours=2),
}


def check_source_rows(**context):
    """원천에 데이터가 들어왔는지 확인한다"""
    from airflow.providers.postgres.hooks.postgres import PostgresHook

    ds = context['ds']
    hook = PostgresHook(postgres_conn_id='shopdb')
    n = hook.get_first(
        "SELECT count(*) FROM shop.orders WHERE ordered_at::date = %s",
        parameters=(ds,))[0]

    print(f'{ds} 원천 주문 건수: {n:,}')
    if n == 0:
        raise ValueError(f'{ds} 원천 데이터가 비어 있습니다. 중단합니다.')
    return n


with DAG(
    dag_id='elt_daily',
    description='쇼핑몰 분석 마트 일일 갱신',
    default_args=default_args,
    start_date=datetime(2026, 6, 1),
    schedule='0 6 * * *',
    catchup=False,
    max_active_runs=1,
    tags=['elt', 'production'],
) as dag:

    start = EmptyOperator(task_id='start')

    # 1단계 — 원천 점검
    check_source = PythonOperator(
        task_id='check_source',
        python_callable=check_source_rows,
    )

    # 2단계 — 스테이징 적재 (멱등하게)
    load_staging = SQLExecuteQueryOperator(
        task_id='load_staging',
        conn_id='shopdb',
        sql="""
            DELETE FROM raw.orders_daily WHERE order_date = '{{ ds }}';

            INSERT INTO raw.orders_daily
            SELECT order_id, customer_id, product_id,
                   ordered_at::date AS order_date,
                   quantity, amount, status, channel
              FROM shop.orders
             WHERE ordered_at::date = '{{ ds }}';
        """,
    )

    # 3단계 — dbt 변환
    dbt_run = BashOperator(
        task_id='dbt_run',
        bash_command=(
            f'cd {DBT_DIR} && '
            'dbt run --target prod --vars \'{"run_date": "{{ ds }}"}\''
        ),
    )

    # 4단계 — dbt 테스트
    dbt_test = BashOperator(
        task_id='dbt_test',
        bash_command=f'cd {DBT_DIR} && dbt test --target prod',
    )

    # 5단계 — 문서 갱신
    dbt_docs = BashOperator(
        task_id='dbt_docs',
        bash_command=f'cd {DBT_DIR} && dbt docs generate --target prod',
    )

    end = EmptyOperator(task_id='end')

    start >> check_source >> load_staging >> dbt_run >> dbt_test
    dbt_test >> dbt_docs >> end
