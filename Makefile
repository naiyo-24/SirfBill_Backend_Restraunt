.PHONY: help init-master-db init-tenant-db create-tenant clean

help: ## Show this help
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | sort | awk 'BEGIN {FS = ":.*?## "}; {printf "\033[36m%-20s\033[0m %s\n", $$1, $$2}'

## Database Setup
init-master-db: ## Initialize the master database (run once)
	@echo "Initializing master database..."
	python scripts/init_master_db.py

init-tenant-db: ## Initialize default tenant database
	python -c "from models.database import init_default_db; init_default_db()"

create-tenant: ## Create a new tenant: `make create-tenant NAME=<name>`
	@echo "Creating tenant $(or $(NAME), unknown)..."
	python -c "from models.tenant_manager import TenantManager; import asyncio; TenantManager().create_tenant('$(or $(NAME), default)', '$(USER)')"

clean: ## Remove all tenant databases (development only)
	@echo "WARNING: This will delete ALL tenant databases!"
	read -p "Are you sure? [y/N] " confirm && [ "$$confirm" = "y" ] || exit 1
	python -c "from models.tenant_manager import TenantManager; import asyncio; asyncio.run(TenantManager().cleanup_all())"

## Development
dev: ## Run in development mode with auto-reload
	uvicorn main:app --reload --host 0.0.0.0 --port 8000

dev-tenant: ## Run multi-tenant mode
	uvicorn main_tenant:app --reload --host 0.0.0.0 --port 8000

test: ## Run tests
	pytest tests/ -v

lint: ## Run linter
	ruff check .

format: ## Format code
	black . && ruff format .