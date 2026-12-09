.PHONY: up down test lint migrate seed
up:
	@test -f .env || cp .env.example .env
	docker compose up --build
down:
	docker compose down
test:
	pytest -q
lint:
	ruff check . && ruff format --check .
migrate:
	docker compose exec api alembic upgrade head
seed:
	python -m app.cli seed --dir ../data/recordings  # needs the no-Docker setup or env pointing at the same DB/storage
