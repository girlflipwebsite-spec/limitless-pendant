FROM python:3.12-slim

RUN apt-get update \
    && apt-get install -y --no-install-recommends ffmpeg libopus0 \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /srv
COPY server/requirements.txt server/requirements.txt
RUN pip install --no-cache-dir -r server/requirements.txt

# The server reuses the proven Mac-tool modules (opus decoding, transcription) unchanged.
COPY pendant/ pendant/
COPY proto/ proto/
COPY server/ server/

WORKDIR /srv/server
ENV PYTHONPATH=/srv:/srv/server PYTHONUNBUFFERED=1
EXPOSE 8000
CMD ["sh", "-c", "alembic upgrade head && uvicorn app.main:create_app --factory --host 0.0.0.0 --port 8000"]
