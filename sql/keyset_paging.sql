-- 키셋 페이지네이션 구현 패턴

-- 첫 페이지: 기준값 없이 시작
SELECT order_id, ordered_at, amount
  FROM perf.orders
 ORDER BY order_id
 LIMIT 20;

-- 다음 페이지: 직전 페이지의 마지막 order_id 를 넘겨받아 사용
SELECT order_id, ordered_at, amount
  FROM perf.orders
 WHERE order_id > 4000000          -- 직전 페이지 마지막 값
 ORDER BY order_id
 LIMIT 20;

-- 정렬 기준이 유일하지 않을 때는 보조 키를 함께 쓴다
SELECT order_id, ordered_at, amount
  FROM perf.orders
 WHERE (ordered_at, order_id) > (TIMESTAMP '2026-06-15 10:00:00', 4000000)
 ORDER BY ordered_at, order_id
 LIMIT 20;
