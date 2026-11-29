# All targets are phony. "all" is the default target (same as `make up`).
.DEFAULT_GOAL := all
.PHONY: all help reset test health up down logs logs-gitlab logs-runner ps restart build pull clean config status runner-status runner-verify runner-register runner-token runner-shell shell stop start

COMPOSE := docker compose --project-directory src

all: up ## Start all services (default target)

help: ## Show this help message
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | sort | awk 'BEGIN {FS = ":.*?## "}; {printf "\033[36m%-15s\033[0m %s\n", $$1, $$2}'

# Validate the Compose file (needs GITLAB_ROOT_PASSWORD set).
test: ## Validate Docker Compose configuration
	@$(COMPOSE) config -q

up: ## Start all services in detached mode
	@$(COMPOSE) up -d

down: ## Stop and remove all services
	@$(COMPOSE) down

logs: ## Follow logs for all services
	@$(COMPOSE) logs -f

logs-gitlab: ## Follow logs for GitLab service
	@$(COMPOSE) logs -f gitlab

logs-runner: ## Follow logs for GitLab Runner service
	@$(COMPOSE) logs -f gitlab-runner

ps: ## Show status of all services
	@$(COMPOSE) ps

restart: ## Restart all services
	@$(COMPOSE) restart

# Services use prebuilt images, so "build" refreshes them.
build: pull ## Pull latest images (services use prebuilt images)

pull: ## Pull latest Docker images
	@$(COMPOSE) pull

clean: ## Stop services and remove volumes
	@$(COMPOSE) down --volumes --remove-orphans

config: ## Show resolved Docker Compose configuration
	@$(COMPOSE) config

status: ps health ## Show status and health of all services
	@echo "=== Runner Verify ==="
	@$(COMPOSE) exec gitlab-runner gitlab-runner verify || echo "Runner not verified"

health: ## Check GitLab health endpoint
	@echo "=== GitLab Health ==="
	@$(COMPOSE) exec gitlab /opt/gitlab/embedded/bin/curl -fsS http://localhost:8929/-/health || echo "GitLab not ready"

shell: ## Open bash shell in GitLab container
	@$(COMPOSE) exec gitlab bash

reset: ## Reset the Environment (stop, remove volumes, images, and orphans)
	@$(COMPOSE) down --volumes --rmi all --remove-orphans

runner-shell: ## Open bash shell in GitLab Runner container
	@$(COMPOSE) exec gitlab-runner bash

runner-status: ## Show GitLab Runner status and verify registration
	@$(COMPOSE) ps gitlab-runner-init gitlab-runner
	@$(COMPOSE) exec gitlab-runner gitlab-runner verify

runner-verify: ## Verify GitLab Runner registration
	@$(COMPOSE) exec gitlab-runner gitlab-runner verify

runner-register: ## Register GitLab Runner (runs init container)
	@$(COMPOSE) run --rm gitlab-runner-init

# Re-seed the runner bootstrap token (e.g. after it expired) without restarting GitLab.
runner-token: ## Re-seed runner bootstrap token
	@$(COMPOSE) exec gitlab sh /opt/runner/post-reconfigure.sh

stop: ## Stop all services without removing them
	@$(COMPOSE) stop

start: ## Start stopped services
	@$(COMPOSE) start
