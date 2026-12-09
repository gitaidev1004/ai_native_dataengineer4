"""모든 DAG가 팀 규칙을 지키는지 검사한다"""
import pytest
from airflow.models import DagBag


@pytest.fixture(scope='session')
def dagbag():
    return DagBag(dag_folder='airflow/dags', include_examples=False)


def test_no_import_errors(dagbag):
    """DAG 파일에 문법 오류가 없어야 한다"""
    assert not dagbag.import_errors, dagbag.import_errors


def test_all_dags_have_tags(dagbag):
    """모든 DAG에 태그가 있어야 한다 (검색과 분류를 위해)"""
    for dag_id, dag in dagbag.dags.items():
        assert dag.tags, f'{dag_id} 에 tags 가 없습니다'


def test_all_dags_have_retries(dagbag):
    """모든 DAG에 재시도 설정이 있어야 한다"""
    for dag_id, dag in dagbag.dags.items():
        retries = dag.default_args.get('retries')
        assert retries is not None and retries >= 1, \
            f'{dag_id} 에 retries 설정이 없습니다'


def test_catchup_disabled(dagbag):
    """의도적으로 허용한 DAG 외에는 catchup 을 꺼야 한다"""
    allowed = {'backfill_history'}
    for dag_id, dag in dagbag.dags.items():
        if dag_id not in allowed:
            assert dag.catchup is False, \
                f'{dag_id} 의 catchup 이 켜져 있습니다'
