"""운영용 ELT 파이프라인 — 실행·품질·신선도를 모두 기록한다"""
from datetime import datetime, timedelta

from airflow import DAG
from airflow.operators.bash import BashOperator
from airflow.operators.empty import EmptyOperator
from airflow.operators.python import PythonOperator
from airflow.providers.common.sql.sensors.sql import SqlSensor
from airflow.providers.postgres.hooks.postgres import PostgresHook
from airflow.utils.trigger_rule import TriggerRule

DBT_DIR = '/opt/airflow/dbt/shop_analytics'
CONN = 'shopdb'


# ---------------------------------------------------------------- 기록
def log_run_start(**context):
    """실행 시작을 기록한다 (재실행을 고려해 UPSERT)"""
    hook = PostgresHook(postgres_conn_id=CONN)
    hook.run("""
        INSERT INTO ops.pipeline_run
            (dag_id, run_date, started_at, status, retry_count)
        VALUES (%s, %s, now(), 'running', 0)
        ON CONFLICT (dag_id, run_date) DO UPDATE
            SET started_at  = now(),
                status      = 'running',
                finished_at = NULL,
                error_message = NULL
    """, parameters=('ops_elt_daily', context['ds']))


def log_run_end(**context):
    """실행 종료를 기록한다. 앞 Task 들의 상태를 모아 판정한다."""
    ti = context['ti']
    states = [ti.get_dagrun().get_task_instance(t).state
              for t in ('dbt_run', 'dbt_test', 'load_results')]
    status = 'failed' if 'failed' in states else 'success'

    hook = PostgresHook(postgres_conn_id=CONN)
    hook.run("""
        UPDATE ops.pipeline_run
           SET finished_at  = now(),
               status       = %s,
               duration_sec = EXTRACT(EPOCH FROM (now() - started_at))
         WHERE dag_id = %s AND run_date = %s
    """, parameters=(status, 'ops_elt_daily', context['ds']))
    print(f'실행 종료: {status}')


# ---------------------------------------------------------------- 점검
def check_source_rows(**context):
    hook = PostgresHook(postgres_conn_id=CONN)
    n = hook.get_first(
        "SELECT count(*) FROM shop.orders WHERE ordered_at::date = %s",
        parameters=(context['ds'],))[0]
    print(f"{context['ds']} 원천 주문 건수: {n:,}")
    if n == 0:
        raise ValueError('원천 데이터가 비어 있습니다')
    return n


def check_freshness(**context):
    """주요 마트의 최신 날짜가 기대와 맞는지 확인한다"""
    hook = PostgresHook(postgres_conn_id=CONN)
    ds = context['ds']
    models = {
        'fct_orders':       'SELECT max(order_date) FROM marts.fct_orders',
        'mart_daily_sales': 'SELECT max(date_key)   FROM marts.mart_daily_sales',
    }
    for name, sql in models.items():
        latest = hook.get_first(sql)[0]
        is_met = latest is not None and str(latest) >= ds
        hook.run("""
            INSERT INTO ops.freshness_check
                (run_date, model_name, last_loaded_at, sla_time, is_met)
            VALUES (%s, %s, now(), TIME '08:00:00', %s)
        """, parameters=(ds, name, is_met))
        print(f'{name}: 최신 {latest} / 충족 {is_met}')


# ------------------------------------------------------------------ DAG
default_args = {
    'owner': 'data_team',
    'retries': 3,
    'retry_delay': timedelta(minutes=5),
    'retry_exponential_backoff': True,
    'execution_timeout': timedelta(hours=2),
}

with DAG(
    dag_id='ops_elt_daily',
    description='운영 ELT 파이프라인 (기록·품질·신선도 포함)',
    default_args=default_args,
    start_date=datetime(2026, 6, 1),
    schedule='0 6 * * *',
    catchup=False,
    max_active_runs=1,
    tags=['production', 'dre'],
) as dag:

    start = EmptyOperator(task_id='start')

    log_start = PythonOperator(
        task_id='log_start', python_callable=log_run_start)

    wait_source = SqlSensor(
        task_id='wait_source',
        conn_id=CONN,
        sql="""SELECT count(*) > 0 FROM shop.orders
                WHERE ordered_at::date = '{{ ds }}'""",
        poke_interval=300,
        timeout=60 * 60 * 3,
        mode='reschedule',
    )

    check_source = PythonOperator(
        task_id='check_source', python_callable=check_source_rows)

    dbt_run = BashOperator(
        task_id='dbt_run',
        bash_command=f'cd {DBT_DIR} && dbt run --target prod',
    )

    dbt_test = BashOperator(
        task_id='dbt_test',
        bash_command=f'cd {DBT_DIR} && dbt test --target prod',
        # 테스트가 실패해도 기록은 남겨야 하므로 뒤 Task 를 막지 않는다
        trigger_rule=TriggerRule.ALL_SUCCESS,
    )

    load_results = BashOperator(
        task_id='load_results',
        bash_command=(
            f'cd {DBT_DIR} && '
            'python /opt/airflow/scripts/load_test_results.py {{ ds }}'
        ),
        trigger_rule=TriggerRule.ALL_DONE,     # 테스트 실패해도 적재
    )

    freshness = PythonOperator(
        task_id='check_freshness',
        python_callable=check_freshness,
        trigger_rule=TriggerRule.ALL_DONE,
    )

    log_end = PythonOperator(
        task_id='log_end',
        python_callable=log_run_end,
        trigger_rule=TriggerRule.ALL_DONE,
    )

    end = EmptyOperator(task_id='end', trigger_rule=TriggerRule.ALL_DONE)

    start >> log_start >> wait_source >> check_source >> dbt_run
    dbt_run >> dbt_test >> load_results >> freshness >> log_end >> end
