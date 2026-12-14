.PHONY: help install setup test lint infra api worker temporal temporal-show temporal-worker

help:
	@echo "make install         - зависимости из uv.lock"
	@echo "make setup           - всё, что нужно до запуска; её зовёт автопроверка"
	@echo "make test            - pytest"
	@echo "make lint            - ruff"
	@echo "make infra           - поднять postgres + rabbitmq (docker compose)"
	@echo "make temporal        - добавить temporal server (:7233) + UI (:8233) + CLI"
	@echo "make temporal-show ID=card-abc123 - история workflow (temporal CLI из docker)"
	@echo "make api             - FastAPI на :8000"
	@echo "make worker          - celery-воркер (очереди card.generate + card.critique)"
	@echo "make temporal-worker - temporal-воркер (workflow + activities)"

# Автопроверка зовёт setup перед тестами. Когда появятся миграции, они встают сюда же.
setup: install

install:
	uv sync

test:
	uv run pytest -q

lint:
	uv run ruff check .

infra:
	docker compose up -d

temporal:
	docker compose --profile temporal up -d

temporal-show:
	docker compose exec temporal-admin-tools temporal workflow show --workflow-id $(ID)

api:
	uv run uvicorn app.main:app --reload --port 8000

worker:
	uv run celery -A app.workers.celery_app worker -Q card.generate,card.critique --concurrency=1 -l info

temporal-worker:
	uv run python -m app.temporal_worker
