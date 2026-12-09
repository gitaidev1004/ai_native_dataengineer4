"""dbt 파이프라인 — 계층별로 나누어 실행한다"""
from datetime import datetime, timedelta

from airflow import DAG
from airflow.operators.bash import BashOperator
from airflow.operators.empty import EmptyOperator

DBT_DIR = '/opt/airflow/dbt/shop_analytics'
DBT_ENV = (
    'DBT_PROFILES_DIR=/opt/airflow/dbt '
    'DBT_PG_PASSWORD_PROD="$DBT_PG_PASSWORD_PROD" '
)


def dbt_task(task_id, command, select=None):
    """dbt 명령 Task 를 만드는 도우미 함수"""
    sel = f' --select {select}' if select else ''
    return BashOperator(
        task_id=task_id,
        bash_command=(
            f'cd {DBT_DIR} && {DBT_ENV} '
            f'dbt {command} --target prod{sel}'
        ),
    )


with DAG(
    dag_id='dbt_pipeline',
    start_date=datetime(2026, 6, 1),
    schedule='0 6 * * *',
    catchup=False,
    max_active_runs=1,
    default_args={
        'owner': 'data_team',
        'retries': 2,
        'retry_delay': timedelta(minutes=5),
        'execution_timeout': timedelta(hours=1),
    },
    tags=['dbt', 'production'],
) as dag:

    start = EmptyOperator(task_id='start')

    deps    = dbt_task('dbt_deps', 'deps')
    seed    = dbt_task('dbt_seed', 'seed')

    stg_run  = dbt_task('staging_run',  'run',  'staging')
    stg_test = dbt_task('staging_test', 'test', 'staging')

    int_run  = dbt_task('intermediate_run',  'run',  'intermediate')
    int_test = dbt_task('intermediate_test', 'test', 'intermediate')

    mart_run  = dbt_task('marts_run',  'run',  'marts')
    mart_test = dbt_task('marts_test', 'test', 'marts')

    docs = dbt_task('dbt_docs', 'docs generate')
    end  = EmptyOperator(task_id='end')

    start >> deps >> seed >> stg_run >> stg_test
    stg_test >> int_run >> int_test
    int_test >> mart_run >> mart_test >> docs >> end
