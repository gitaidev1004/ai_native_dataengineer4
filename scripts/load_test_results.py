"""dbt 테스트 결과를 ops.quality_result 에 적재한다"""
import json
import sys
from datetime import date

import psycopg2

RESULTS = 'target/run_results.json'
MANIFEST = 'target/manifest.json'

# 테스트 이름에서 품질 축을 추론한다
DIMENSION_MAP = {
    'not_null':        '완전성',
    'unique':          '유일성',
    'relationships':   '정확성',
    'accepted_values': '유효성',
    'positive_value':  '유효성',
    'volume_anomaly':  '완전성',
    'not_future_date': '적시성',
    'assert_':         '일관성',
}


def guess_dimension(node_name):
    for key, dim in DIMENSION_MAP.items():
        if node_name.startswith(key) or key in node_name:
            return dim
    return '기타'


def main(run_date):
    with open(RESULTS, encoding='utf-8') as f:
        results = json.load(f)
    with open(MANIFEST, encoding='utf-8') as f:
        manifest = json.load(f)

    rows = []
    for r in results['results']:
        uid = r['unique_id']
        if not uid.startswith('test.'):
            continue                       # 모델은 건너뛴다

        node = manifest['nodes'].get(uid, {})
        name = node.get('name', uid.split('.')[-1])
        attached = node.get('attached_node') or ''
        model = attached.split('.')[-1] if attached else '-'

        rows.append((
            run_date,
            model,
            name,
            guess_dimension(name),
            r['status'],                    # pass / fail / error / skipped
            r.get('failures') or 0,
            results['metadata']['generated_at'],
        ))

    conn = psycopg2.connect(dbname='shopdb', user='analytics_prod')
    with conn, conn.cursor() as cur:
        cur.executemany(
            """INSERT INTO ops.quality_result
                 (run_date, model_name, test_name, dimension,
                  status, failed_rows, checked_at)
               VALUES (%s, %s, %s, %s, %s, %s, %s)""",
            rows)
    conn.close()
    print(f'{len(rows)}건 적재 완료')


if __name__ == '__main__':
    main(sys.argv[1] if len(sys.argv) > 1 else date.today().isoformat())
