from airflow.operators.python import PythonOperator
from airflow.utils.trigger_rule import TriggerRule


def notify_failure(context):
    """Task 실패 시 호출된다"""
    ti = context['task_instance']
    dag_id = ti.dag_id
    task_id = ti.task_id
    ds = context['ds']
    log_url = ti.log_url

    message = (
        f'[실패] {dag_id}.{task_id}\n'
        f'대상 날짜: {ds}\n'
        f'시도 횟수: {ti.try_number}\n'
        f'로그: {log_url}'
    )
    print(message)
    # 실제 운영에서는 여기서 메신저 웹훅을 호출한다
    # send_webhook(message)


# 기본값에 넣어 모든 Task 에 적용한다
default_args = {
    'on_failure_callback': notify_failure,
    'retries': 2,
}

# DAG 전체가 실패했을 때만 도는 정리 Task
cleanup = PythonOperator(
    task_id='cleanup',
    python_callable=lambda: print('임시 파일을 정리합니다'),
    trigger_rule=TriggerRule.ALL_DONE,     # 앞이 실패해도 실행
)
