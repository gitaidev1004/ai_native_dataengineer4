def extract(**context):
    """건수를 세어 XCom 으로 넘긴다"""
    row_count = 5482
    # return 값이 자동으로 XCom 에 저장된다
    return row_count


def report(**context):
    """앞 Task 가 남긴 값을 꺼내 쓴다"""
    ti = context['ti']                       # TaskInstance
    n = ti.xcom_pull(task_ids='extract')
    print(f'적재 건수: {n:,}')

    # 명시적으로 밀어 넣을 수도 있다
    ti.xcom_push(key='status', value='ok')
