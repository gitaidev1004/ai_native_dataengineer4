-- 보존 기간이 지난 파티션을 자동으로 삭제한다
--   파티셔닝을 해 두면 DELETE 없이 DROP 으로 즉시 끝난다

DO $$
DECLARE
    cutoff date := date_trunc('month', CURRENT_DATE
                              - interval '24 months')::date;
    part   record;
BEGIN
    FOR part IN
        SELECT c.relname
          FROM pg_class c
          JOIN pg_namespace n ON n.oid = c.relnamespace
         WHERE n.nspname = 'perf'
           AND c.relname ~ '^orders_p[0-9]{6}$'
           AND to_date(right(c.relname, 6), 'YYYYMM') < cutoff
    LOOP
        RAISE NOTICE '삭제: %', part.relname;
        EXECUTE format('DROP TABLE perf.%I', part.relname);
    END LOOP;
END $$;
