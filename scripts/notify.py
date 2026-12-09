"""운영 알림 전송 — 등급에 따라 다른 경로로 보낸다"""
import json
import os
import urllib.request

WEBHOOK_URL = os.environ.get('OPS_WEBHOOK_URL')

LEVELS = {
    'P1': {'emoji': '[긴급]', 'mention': '@here'},
    'P2': {'emoji': '[경고]', 'mention': ''},
    'P3': {'emoji': '[주의]', 'mention': ''},
    'INFO': {'emoji': '[정보]', 'mention': ''},
}


def send(level, title, lines, link=None):
    """메신저 웹훅으로 알림을 보낸다"""
    cfg = LEVELS.get(level, LEVELS['INFO'])
    body = [f"{cfg['emoji']} {cfg['mention']} {title}".strip()]
    body.extend(f'  · {ln}' for ln in lines)
    if link:
        body.append(f'  자세히: {link}')
    text = '\n'.join(body)

    if not WEBHOOK_URL:
        print('[웹훅 미설정 — 출력으로 대체]')
        print(text)
        return

    req = urllib.request.Request(
        WEBHOOK_URL,
        data=json.dumps({'text': text}).encode('utf-8'),
        headers={'Content-Type': 'application/json'},
    )
    with urllib.request.urlopen(req, timeout=10) as resp:
        print(f'알림 전송 완료 ({resp.status})')


def notify_task_failure(context):
    """Airflow on_failure_callback 에 연결한다"""
    ti = context['task_instance']
    send(
        'P2',
        f'{ti.dag_id}.{ti.task_id} 실패',
        [f"대상 날짜: {context['ds']}",
         f'시도 횟수: {ti.try_number}',
         f'소요: {ti.duration:.0f}초' if ti.duration else '소요: -'],
        link=ti.log_url,
    )
