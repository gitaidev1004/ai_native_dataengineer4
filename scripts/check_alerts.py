"""감지 규칙을 평가해 알림을 보낸다. DAG 마지막 Task 로 실행한다."""
import sys

import psycopg2
from notify import send

RULES = [
    # (이름, 등급, 조건 SQL — 한 행이라도 나오면 알림)
    ('운영 마트 비어 있음', 'P1', """
        SELECT 'mart_daily_sales' AS model, count(*) AS n
          FROM marts.mart_daily_sales
        HAVING count(*) = 0
    """),
    ('품질 테스트 다수 실패', 'P1', """
        SELECT run_date, count(*) AS failed
          FROM ops.quality_result
         WHERE run_date = %(ds)s AND status = 'failed'
         GROUP BY 1
        HAVING count(*) >= 10
    """),
    ('신선도 미충족', 'P2', """
        SELECT model_name, last_loaded_at
          FROM ops.freshness_check
         WHERE run_date = %(ds)s AND NOT is_met
    """),
    ('품질 테스트 실패', 'P3', """
        SELECT model_name, test_name, failed_rows
          FROM ops.quality_result
         WHERE run_date = %(ds)s AND status = 'failed'
         LIMIT 5
    """),
    ('에러 버짓 80% 초과', 'P3', """
        SELECT slo_name, budget_used_pct
          FROM ops.v_slo_status
         WHERE budget_used_pct >= 80
    """),
]


def main(ds):
    conn = psycopg2.connect(dbname='shopdb', user='analytics_prod')
    fired = 0
    with conn, conn.cursor() as cur:
        for name, level, sql in RULES:
            cur.execute(sql, {'ds': ds})
            rows = cur.fetchall()
            if rows:
                fired += 1
                lines = [' | '.join(str(v) for v in r) for r in rows[:5]]
                send(level, f'{name} ({ds})', lines)
    conn.close()
    print(f'{fired}건의 알림을 보냈습니다')


if __name__ == '__main__':
    main(sys.argv[1])
