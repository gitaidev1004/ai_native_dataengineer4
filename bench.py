"""쿼리 실행 시간을 여러 번 재어 중앙값을 보고한다"""
import subprocess, os, statistics, sys

ENV = dict(os.environ, PGHOST='/tmp', PGUSER='postgres', PGDATABASE='shopdb')

def run_once(sql):
    r = subprocess.run(
        ['psql', '-X', '-tA', '-v', 'ON_ERROR_STOP=1',
         '-c', 'SET search_path TO perf',
         '-c', 'EXPLAIN (ANALYZE, COSTS OFF, TIMING OFF, SUMMARY ON) ' + sql],
        capture_output=True, text=True, env=ENV)
    for line in r.stdout.splitlines():
        if line.startswith('Execution Time:'):
            return float(line.split()[2])
    print(r.stderr[:300]); return None

def bench(name, sql, n=5):
    ts = [run_once(sql) for _ in range(n)]
    ts = [t for t in ts if t is not None]
    print('%-38s  중앙값 %9.2f ms   (최소 %.2f / 최대 %.2f)'
          % (name, statistics.median(ts), min(ts), max(ts)))
    return statistics.median(ts)

CASES = [
 ('NOT IN 서브쿼리',
  "SELECT count(*) FROM customers c WHERE c.customer_id NOT IN "
  "(SELECT customer_id FROM orders WHERE status='CANCELLED')"),
 ('NOT EXISTS',
  "SELECT count(*) FROM customers c WHERE NOT EXISTS "
  "(SELECT 1 FROM orders o WHERE o.customer_id=c.customer_id "
  "AND o.status='CANCELLED')"),
 ('DISTINCT',
  "SELECT count(*) FROM (SELECT DISTINCT customer_id FROM orders) t"),
 ('GROUP BY',
  "SELECT count(*) FROM (SELECT customer_id FROM orders GROUP BY 1) t"),
 ('OR 조건',
  "SELECT count(*) FROM orders WHERE status='CANCELLED' OR status='PENDING'"),
 ('IN 목록',
  "SELECT count(*) FROM orders WHERE status IN ('CANCELLED','PENDING')"),
 ('함수를 컬럼에 적용',
  "SELECT count(*) FROM orders WHERE date_trunc('day', ordered_at) "
  "= DATE '2026-06-15'"),
 ('범위 조건으로 변환',
  "SELECT count(*) FROM orders WHERE ordered_at >= DATE '2026-06-15' "
  "AND ordered_at < DATE '2026-06-16'"),
 ('SELECT * (전체 컬럼)',
  "SELECT count(*) FROM (SELECT * FROM orders WHERE ordered_at >= "
  "DATE '2026-06-01') t"),
 ('필요한 컬럼만',
  "SELECT count(*) FROM (SELECT order_id, amount FROM orders WHERE "
  "ordered_at >= DATE '2026-06-01') t"),
]

if __name__ == '__main__':
    for nm, q in CASES:
        bench(nm, q)
