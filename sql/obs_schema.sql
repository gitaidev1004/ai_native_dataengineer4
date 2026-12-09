-- (3) 스키마: 컬럼 구성이 바뀌었는지 비교한다
CREATE TABLE IF NOT EXISTS ops.schema_snapshot (
    captured_on date        NOT NULL,
    table_name  varchar(80) NOT NULL,
    column_name varchar(80) NOT NULL,
    data_type   varchar(40) NOT NULL,
    PRIMARY KEY (captured_on, table_name, column_name)
);

-- 오늘 스냅숏을 남긴다
INSERT INTO ops.schema_snapshot
SELECT CURRENT_DATE, table_name, column_name, data_type
  FROM information_schema.columns
 WHERE table_schema = 'marts'
ON CONFLICT DO NOTHING;

-- 어제와 비교해 바뀐 것을 찾는다
SELECT coalesce(t.table_name, y.table_name)   AS table_name,
       coalesce(t.column_name, y.column_name) AS column_name,
       CASE WHEN y.column_name IS NULL THEN '추가'
            WHEN t.column_name IS NULL THEN '삭제'
            ELSE '타입 변경' END              AS change_type,
       y.data_type                            AS before_type,
       t.data_type                            AS after_type
  FROM (SELECT * FROM ops.schema_snapshot
         WHERE captured_on = CURRENT_DATE) t
  FULL OUTER JOIN
       (SELECT * FROM ops.schema_snapshot
         WHERE captured_on = CURRENT_DATE - 1) y
    ON t.table_name = y.table_name AND t.column_name = y.column_name
 WHERE t.column_name IS NULL
    OR y.column_name IS NULL
    OR t.data_type <> y.data_type;
