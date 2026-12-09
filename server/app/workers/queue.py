"""Job queue. Redis + RQ in production; "inline" runs the job in-process
(tests and quick local dev without Redis)."""

import logging

from app.core.config import get_settings

log = logging.getLogger(__name__)

QUEUE_NAME = "rememo"


def _rq_queue():
    import redis
    from rq import Queue

    return Queue(QUEUE_NAME, connection=redis.Redis.from_url(get_settings().redis_url))


def _enqueue(func_name: str, record_id: str) -> None:
    settings = get_settings()
    from app.workers import tasks

    func = getattr(tasks, func_name)
    if settings.queue_mode == "inline":
        try:
            func(record_id)
        except Exception:  # noqa: BLE001 - status is already stored on the row
            log.exception("inline job %s(%s) failed", func_name, record_id)
        return
    from rq import Retry

    _rq_queue().enqueue(
        f"app.workers.tasks.{func_name}",
        record_id,
        retry=Retry(max=max(settings.job_max_retries - 1, 0), interval=[10, 60, 300]),
        job_timeout=3600,
    )


def enqueue_recording(recording_id: str) -> None:
    _enqueue("process_recording_job", recording_id)


def enqueue_export(job_id: str) -> None:
    _enqueue("run_export_job", job_id)
