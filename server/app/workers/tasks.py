from app.core.storage import get_storage
from app.db.session import db_session
from app.services.exporter import run_export
from app.services.processing import process_recording


def process_recording_job(recording_id: str) -> None:
    with db_session() as db:
        process_recording(db, get_storage(), recording_id)


def run_export_job(job_id: str) -> None:
    with db_session() as db:
        run_export(db, get_storage(), job_id)
