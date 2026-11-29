.DEFAULT_GOAL := help
.PHONY: help install test test-unit test-integration lint format format-check \
        ci run up up-build build down logs logs-api ps shell \
        db-upgrade db-current db-migration anvisa-import anvisa-import-sample \
        frontend-install frontend-dev frontend-lint frontend-format \
        frontend-check frontend-test frontend-build

-include .env

BACKEND_DIR := backend
POETRY := poetry -C $(BACKEND_DIR)
RUFF := $(POETRY) run ruff
DATABASE_URL_LOCAL := $(subst @db:,@localhost:,$(DATABASE_URL))

FRONTEND := npm --prefix frontend

help:
	@echo "Comandos disponíveis:"
	@echo ""
	@echo "  Backend:"
	@echo "    make install          - instala as dependências (Poetry)"
	@echo "    make run              - inicia a API fora do Docker"
	@echo "    make test             - executa todos os testes (Pytest)"
	@echo "    make test-unit        - executa os testes unitários"
	@echo "    make test-integration - executa os testes de integração"
	@echo "    make lint             - verifica o código (Ruff)"
	@echo "    make format           - formata o código (Ruff)"
	@echo "    make format-check     - confere a formatação sem alterar arquivos"
	@echo "    make ci               - formatação, lint e testes do backend"
	@echo ""
	@echo "  Banco de dados:"
	@echo "    make db-upgrade       - aplica as migrations no container da API"
	@echo "    make db-current       - mostra a versão atual do banco"
	@echo "    make db-migration msg=\"descricao\" - gera uma migration pelos modelos"
	@echo "    make anvisa-import    - importa a base completa da Anvisa"
	@echo "    make anvisa-import-sample - importa a amostra versionada no projeto"
	@echo ""
	@echo "  Frontend:"
	@echo "    make frontend-install - instala as dependências (npm ci)"
	@echo "    make frontend-dev     - inicia o Vite fora do Docker"
	@echo "    make frontend-lint    - verifica o código (Biome)"
	@echo "    make frontend-format  - formata o código (Biome)"
	@echo "    make frontend-check   - lint e formatação sem alterar arquivos"
	@echo "    make frontend-test    - testes unitários e de integração (Vitest)"
	@echo "    make frontend-build   - gera o build de produção"
	@echo ""
	@echo "  Docker:"
	@echo "    make up               - sobe os serviços"
	@echo "    make up-build         - reconstrói as imagens e sobe os serviços"
	@echo "    make build            - apenas reconstrói as imagens"
	@echo "    make down             - para e remove os containers"
	@echo "    make logs             - acompanha os logs de todos os serviços"
	@echo "    make logs-api         - acompanha os logs da API"
	@echo "    make ps               - mostra o estado dos serviços"
	@echo "    make shell            - abre um shell no container da API"

install:
	$(POETRY) install --no-root

run:
	cd $(BACKEND_DIR) && DATABASE_URL="$(DATABASE_URL_LOCAL)" poetry run uvicorn app.main:app --reload

test:
	cd $(BACKEND_DIR) && poetry run pytest

test-unit:
	cd $(BACKEND_DIR) && poetry run pytest tests/unit

test-integration:
	cd $(BACKEND_DIR) && poetry run pytest tests/integration

lint:
	$(RUFF) check .

format:
	$(RUFF) format .

format-check:
	$(RUFF) format --check .

ci: format-check lint test

db-upgrade:
	docker compose exec -T api alembic upgrade head

db-current:
	docker compose exec -T api alembic current

db-migration:
	cd $(BACKEND_DIR) && DATABASE_URL="$(DATABASE_URL_LOCAL)" poetry run alembic revision --autogenerate -m "$(msg)"

anvisa-import:
	docker compose exec -T api python -m app.scripts.import_anvisa

anvisa-import-sample:
	docker compose exec -T api python -m app.scripts.import_anvisa data/medicamentos_amostra.csv

up:
	docker compose up -d

up-build:
	docker compose up -d --build

build:
	docker compose build

down:
	docker compose down

logs:
	docker compose logs -f

logs-api:
	docker compose logs -f api

ps:
	docker compose ps

shell:
	docker compose exec api sh

frontend-install:
	$(FRONTEND) ci

frontend-dev:
	$(FRONTEND) run dev

frontend-lint:
	$(FRONTEND) run lint

frontend-format:
	$(FRONTEND) run format

frontend-check:
	$(FRONTEND) run check

frontend-test:
	$(FRONTEND) run test

frontend-build:
	$(FRONTEND) run build
