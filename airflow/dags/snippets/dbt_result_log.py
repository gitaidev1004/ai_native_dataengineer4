"""dbt 실행 결과(run_results.json)를 테이블에 적재한다"""
import json
from datetime import datetime


def load_dbt_results(**context):
    from airflow.providers.postgres.hooks.postgres import PostgresHook

    path = '/opt/airflow/dbt/shop_analytics/target/run_results.json'
    with open(path, encoding='utf-8') as f:
        results = json.load(f)

    rows = []
    for r in results['results']:
        rows.append((
            context['ds'],
            results['metadata']['invocation_id'],
            r['unique_id'],
            r['status'],
            round(r['execution_time'], 3),
            r.get('message'),
        ))

    hook = PostgresHook(postgres_conn_id='shopdb')
    hook.insert_rows(
        table='ops.dbt_run_results',
        rows=rows,
        target_fields=['run_date', 'invocation_id', 'node_id',
                       'status', 'execution_sec', 'message'],
    )
    print(f'{len(rows)}건의 실행 결과를 적재했습니다')
