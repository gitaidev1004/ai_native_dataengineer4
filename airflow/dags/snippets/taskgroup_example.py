from airflow.utils.task_group import TaskGroup

with TaskGroup(group_id='staging') as tg_staging:
    for name in ['customers', 'orders', 'order_items', 'products']:
        BashOperator(
            task_id=f'stg_{name}',
            bash_command=(
                f'cd {DBT_DIR} && dbt run --select stg_shop__{name}'
            ),
        )

with TaskGroup(group_id='marts') as tg_marts:
    dims = BashOperator(
        task_id='dimensions',
        bash_command=f'cd {DBT_DIR} && dbt run --select dim_*',
    )
    facts = BashOperator(
        task_id='facts',
        bash_command=f'cd {DBT_DIR} && dbt run --select fct_*',
    )
    marts = BashOperator(
        task_id='analytics',
        bash_command=f'cd {DBT_DIR} && dbt run --select mart_*',
    )
    dims >> facts >> marts

start >> tg_staging >> tg_marts >> end
