-- =====================================================================
--  VOL.4 성능 실습용 대용량 데이터 생성 스크립트
--  난수를 쓰지 않으므로 누가 실행해도 같은 데이터가 만들어진다.
--  생성 시간: 약 1~3분 (PC 성능에 따라 다름)
-- =====================================================================
DROP SCHEMA IF EXISTS perf CASCADE;
CREATE SCHEMA perf;
SET search_path TO perf;

-- 고객 10만 명
CREATE TABLE customers (
    customer_id integer PRIMARY KEY,
    name        varchar(40) NOT NULL,
    region      varchar(20) NOT NULL,
    grade       varchar(10) NOT NULL,
    joined_at   date        NOT NULL
);

INSERT INTO customers
SELECT i,
       '고객' || i,
       (ARRAY['서울','서울','서울','부산','부산','인천','인천',
              '대구','대전','광주'])[(i % 10) + 1],
       CASE WHEN i % 50 = 0 THEN 'VIP'
            WHEN i % 10 = 0 THEN 'GOLD'
            ELSE 'BASIC' END,
       DATE '2024-01-01' + ((i * 7) % 730)
  FROM generate_series(1, 100000) AS i;

-- 상품 1천 개
CREATE TABLE products (
    product_id  integer PRIMARY KEY,
    name        varchar(40) NOT NULL,
    category    varchar(20) NOT NULL,
    price       integer     NOT NULL,
    cost        integer     NOT NULL
);

INSERT INTO products
SELECT i,
       '상품' || i,
       (ARRAY['노트북','모니터','주변기기','의류','식품',
              '도서','가전','스포츠'])[(i % 8) + 1],
       ((i * 37) % 200 + 1) * 5000,
       ((i * 37) % 200 + 1) * 5000 * 62 / 100
  FROM generate_series(1, 1000) AS i;

-- 주문 500만 건 (2024-01-01 ~ 2026-06-30, 912일)
CREATE TABLE orders (
    order_id    bigint      PRIMARY KEY,
    customer_id integer     NOT NULL,
    product_id  integer     NOT NULL,
    ordered_at  timestamp   NOT NULL,
    quantity    smallint    NOT NULL,
    amount      integer     NOT NULL,
    status      varchar(12) NOT NULL,
    channel     varchar(10) NOT NULL
);

INSERT INTO orders
SELECT i,
       (i * 13 % 100000) + 1,
       (i * 7  % 1000) + 1,
       (DATE '2024-01-01' + (i % 912))
           + ((i % 86400) || ' seconds')::interval,
       (i % 5) + 1,
       (((i * 7) % 1000 + 1) * 37 % 200 + 1) * 5000 * ((i % 5) + 1),
       CASE WHEN i % 100 < 90 THEN 'COMPLETED'
            WHEN i % 100 < 96 THEN 'PENDING'
            ELSE 'CANCELLED' END,
       (ARRAY['WEB','APP','APP','MOBILE'])[(i % 4) + 1]
  FROM generate_series(1, 5000000) AS i;
