-- (1) 신선도: 각 모델의 최신 데이터 시각을 기록한다
INSERT INTO ops.freshness_check
    (run_date, model_name, last_loaded_at, sla_time, is_met)
SELECT CURRENT_DATE,
       'fct_orders',
       max(order_date)::timestamp,
       TIME '08:00:00',
       max(order_date) >= CURRENT_DATE - 1
         AND localtime < TIME '08:00:00'
  FROM marts.fct_orders;
