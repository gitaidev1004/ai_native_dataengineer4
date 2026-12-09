-- 개발용 샘플 데이터 만들기
--   운영 전체를 복사하는 대신 최근 1개월 + 1% 샘플만 가져온다

CREATE TABLE dev.orders_sample AS
SELECT *
  FROM prod.orders
 WHERE ordered_at >= CURRENT_DATE - INTERVAL '1 month'
   AND mod(abs(hashtext(customer_id::text)), 100) = 0;   -- 1% 샘플

-- 참조 무결성을 지키려면 관련 차원도 함께 가져온다
CREATE TABLE dev.customers_sample AS
SELECT *
  FROM prod.customers
 WHERE customer_id IN (SELECT DISTINCT customer_id
                         FROM dev.orders_sample);
