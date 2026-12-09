"""가장 단순한 DAG — 구조를 익히기 위한 예제"""
from datetime import datetime, timedelta

from airflow import DAG
from airflow.operators.bash import BashOperator
from airflow.operators.python import PythonOperator

# 모든 Task에 공통으로 적용할 기본값
default_args = {
    'owner': 'data_team',
    'retries': 2,                               # 실패 시 2번 재시도
    'retry_delay': timedelta(minutes=5),        # 5분 간격
    'email_on_failure': False,
}


def say_hello(**context):
    """PythonOperator가 호출할 함수"""
    ds = context['ds']                 # 실행 대상 날짜 (YYYY-MM-DD)
    print(f'안녕하세요. 처리 대상 날짜는 {ds} 입니다.')
    return ds


with DAG(
    dag_id='hello_dag',
    description='Airflow 구조를 익히기 위한 첫 DAG',
    default_args=default_args,
    start_date=datetime(2026, 6, 1),
    schedule='0 6 * * *',              # 매일 06:00
    catchup=False,                     # 과거분 소급 실행 안 함
    max_active_runs=1,                 # 동시에 한 번만 실행
    tags=['example', 'tutorial'],
) as dag:

    start = BashOperator(
        task_id='start',
        bash_command='echo "파이프라인을 시작합니다"',
    )

    hello = PythonOperator(
        task_id='say_hello',
        python_callable=say_hello,
    )

    end = BashOperator(
        task_id='end',
        bash_command='echo "완료: {{ ds }}"',
    )

    start >> hello >> end
