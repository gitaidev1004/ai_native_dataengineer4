def evaluate_slo(**context):
    """정의된 SLO 를 모두 평가해 결과를 반환한다"""
    from airflow.providers.postgres.hooks.postgres import PostgresHook

    hook = PostgresHook(postgres_conn_id='shopdb')
    ds = context['ds']

    QUERIES = {
        'availability': """
            SELECT round(count(*) FILTER (WHERE status LIKE 'success%%')
                         * 100.0 / nullif(count(*), 0), 2)
              FROM ops.pipeline_run
             WHERE run_date > %s::date - %s
        """,
        'freshness': """
            SELECT round(count(*) FILTER (WHERE is_met)
                         * 100.0 / nullif(count(*), 0), 2)
              FROM ops.freshness_check
             WHERE run_date > %s::date - %s
        """,
        'quality': """
            SELECT round(count(*) FILTER (WHERE status = 'passed')
                         * 100.0 / nullif(count(*), 0), 2)
              FROM ops.quality_result
             WHERE run_date > %s::date - %s
               AND status <> 'skipped'
        """,
    }

    slos = hook.get_records(
        "SELECT slo_name, sli_type, target_pct, window_days "
        "FROM ops.slo_definition")

    breached = []
    for name, sli_type, target, window in slos:
        sli = hook.get_first(QUERIES[sli_type], parameters=(ds, window))[0]
        met = sli is not None and sli >= target
        mark = 'OK' if met else 'BREACH'
        print(f'[{mark}] {name}: {sli}% (목표 {target}%, {window}일)')
        if not met:
            breached.append((name, sli, target))

    if breached:
        lines = [f'- {n}: {s}% (목표 {t}%)' for n, s, t in breached]
        print('SLO 미달:\n' + '\n'.join(lines))

    return {'breached': len(breached)}
