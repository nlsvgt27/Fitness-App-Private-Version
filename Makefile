.PHONY: help up down backend mcp logs clean setup-venv test

help:  ## Zeigt diese Hilfe
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | awk 'BEGIN {FS = ":.*?## "}; {printf "\033[36m%-20s\033[0m %s\n", $$1, $$2}'

up:  ## Startet alle Services (Docker)
	docker compose -f docker/docker-compose.yml up -d

up-mcp:  ## Startet alle Services inkl. MCP Server
	docker compose -f docker/docker-compose.yml --profile mcp up -d

down:  ## Stoppt alle Services
	docker compose -f docker/docker-compose.yml down

backend:  ## Startet nur Backend (ohne Docker, mit venv)
	cd backend && . venv/bin/activate && uvicorn app.main:app --reload --port 8000

mcp:  ## Startet nur MCP Server (ohne Docker, mit venv)
	cd mcp-server && . venv/bin/activate && python -m app.main

backend-docker:  ## Startet nur Backend + MongoDB (Docker)
	docker compose -f docker/docker-compose.backend.yml up -d

logs:  ## Zeigt alle Logs
	docker compose -f docker/docker-compose.yml logs -f

logs-backend:  ## Zeigt nur Backend-Logs
	docker compose -f docker/docker-compose.yml logs -f backend

setup-venv:  ## Erstellt venv für Backend und MCP
	cd backend && python3 -m venv venv && . venv/bin/activate && pip install -r requirements.txt
	cd mcp-server && python3 -m venv venv && . venv/bin/activate && pip install -r requirements.txt

test:  ## Backend-Tests ausführen
	cd backend && . venv/bin/activate && pytest

clean:  ## Löscht Docker-Container und Volumes
	docker compose -f docker/docker-compose.yml down -v --remove-orphans
