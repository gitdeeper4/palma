# PALMA Makefile
# Development and deployment automation

.PHONY: help install dev test lint format clean docs run dashboard api pipeline docker db shell

SHELL := /bin/bash
PROJECT := palma
PYTHON := python3
PIP := pip
VERSION := $(shell $(PYTHON) -c "from palma import __version__; print(__version__)")

# Colors for output
COLOR_RESET = \033[0m
COLOR_GREEN = \033[32m
COLOR_YELLOW = \033[33m
COLOR_CYAN = \033[36m

## Show help
help:
	@printf "${COLOR_CYAN}PALMA Makefile Commands${COLOR_RESET}\n"
	@printf "${COLOR_YELLOW}Usage:${COLOR_RESET} make [target]\n\n"
	@awk 'BEGIN {FS = ":.*##"; printf "${COLOR_GREEN}Targets:${COLOR_RESET}\n"} /^[a-zA-Z_-]+:.*?##/ { printf "  ${COLOR_CYAN}%-20s${COLOR_RESET} %s\n", $$1, $$2 }' $(MAKEFILE_LIST)

## Install package in development mode
install:
	@printf "${COLOR_GREEN}Installing PALMA...${COLOR_RESET}\n"
	$(PIP) install -e .

## Install development dependencies
dev:
	@printf "${COLOR_GREEN}Installing development dependencies...${COLOR_RESET}\n"
	$(PIP) install -e ".[dev]"

## Install all extras
all:
	@printf "${COLOR_GREEN}Installing all extras...${COLOR_RESET}\n"
	$(PIP) install -e ".[all]"

## Run tests
test:
	@printf "${COLOR_GREEN}Running tests...${COLOR_RESET}\n"
	pytest tests/ -v --cov=$(PROJECT) --cov-report=term --cov-report=html

## Run unit tests only
test-unit:
	@printf "${COLOR_GREEN}Running unit tests...${COLOR_RESET}\n"
	pytest tests/unit/ -v

## Run integration tests
test-integration:
	@printf "${COLOR_GREEN}Running integration tests...${COLOR_RESET}\n"
	pytest tests/integration/ -v

## Run tests with coverage report
coverage:
	@printf "${COLOR_GREEN}Running tests with coverage...${COLOR_RESET}\n"
	pytest tests/ -v --cov=$(PROJECT) --cov-report=html --cov-report=xml
	@printf "${COLOR_GREEN}Coverage report generated in htmlcov/ index.html${COLOR_RESET}\n"

## Lint code (ruff)
lint:
	@printf "${COLOR_GREEN}Linting with ruff...${COLOR_RESET}\n"
	ruff check $(PROJECT)/ tests/
	@printf "${COLOR_GREEN}✓ Linting passed${COLOR_RESET}\n"

## Type check (mypy)
typecheck:
	@printf "${COLOR_GREEN}Type checking with mypy...${COLOR_RESET}\n"
	mypy $(PROJECT)/ tests/
	@printf "${COLOR_GREEN}✓ Type checking passed${COLOR_RESET}\n"

## Format code (black + isort)
format:
	@printf "${COLOR_GREEN}Formatting code...${COLOR_RESET}\n"
	black $(PROJECT)/ tests/
	isort $(PROJECT)/ tests/
	@printf "${COLOR_GREEN}✓ Code formatted${COLOR_RESET}\n"

## Check formatting
check-format:
	@printf "${COLOR_GREEN}Checking formatting...${COLOR_RESET}\n"
	black --check $(PROJECT)/ tests/
	isort --check-only $(PROJECT)/ tests/
	@printf "${COLOR_GREEN}✓ Formatting check passed${COLOR_RESET}\n"

## Security check (bandit)
security:
	@printf "${COLOR_GREEN}Running security checks...${COLOR_RESET}\n"
	bandit -r $(PROJECT)/ -c pyproject.toml
	@printf "${COLOR_GREEN}✓ Security checks passed${COLOR_RESET}\n"

## Run all quality checks (lint, type, format, security)
check: lint typecheck check-format security
	@printf "${COLOR_GREEN}✓ All quality checks passed${COLOR_RESET}\n"

## Clean build artifacts
clean:
	@printf "${COLOR_GREEN}Cleaning build artifacts...${COLOR_RESET}\n"
	rm -rf build/
	rm -rf dist/
	rm -rf *.egg-info
	rm -rf .pytest_cache/
	rm -rf .mypy_cache/
	rm -rf .ruff_cache/
	rm -rf htmlcov/
	rm -rf coverage.xml
	rm -rf .coverage
	find . -type d -name __pycache__ -exec rm -rf {} + 2>/dev/null || true
	find . -type f -name "*.pyc" -delete
	@printf "${COLOR_GREEN}✓ Clean complete${COLOR_RESET}\n"

## Build package
build: clean
	@printf "${COLOR_GREEN}Building package...${COLOR_RESET}\n"
	$(PYTHON) -m build
	@printf "${COLOR_GREEN}✓ Package built in dist/${COLOR_RESET}\n"

## Upload to PyPI (requires credentials)
upload: build
	@printf "${COLOR_GREEN}Uploading to PyPI...${COLOR_RESET}\n"
	twine check dist/*
	twine upload dist/*
	@printf "${COLOR_GREEN}✓ Package uploaded to PyPI${COLOR_RESET}\n"

## Upload to TestPyPI
test-upload: build
	@printf "${COLOR_GREEN}Uploading to TestPyPI...${COLOR_RESET}\n"
	twine check dist/*
	twine upload --repository testpypi dist/*
	@printf "${COLOR_GREEN}✓ Package uploaded to TestPyPI${COLOR_RESET}\n"

## Build documentation
docs:
	@printf "${COLOR_GREEN}Building documentation...${COLOR_RESET}\n"
	cd docs && make html
	@printf "${COLOR_GREEN}✓ Documentation built in docs/_build/html/${COLOR_RESET}\n"

## Serve documentation locally
docs-serve:
	@printf "${COLOR_GREEN}Serving documentation at http://localhost:8000${COLOR_RESET}\n"
	cd docs/_build/html && $(PYTHON) -m http.server 8000

## Run CLI command
cli:
	@printf "${COLOR_GREEN}Running PALMA CLI...${COLOR_RESET}\n"
	$(PYTHON) -m $(PROJECT) $(filter-out $@,$(MAKECMDGOALS))

## Run dashboard locally
dashboard:
	@printf "${COLOR_GREEN}Starting dashboard at http://localhost:8501${COLOR_RESET}\n"
	streamlit run dashboard/app.py

## Run API server locally
api:
	@printf "${COLOR_GREEN}Starting API server at http://localhost:8000${COLOR_RESET}\n"
	uvicorn dashboard.api.main:app --reload --port 8000

## Run data pipeline
pipeline:
	@printf "${COLOR_GREEN}Running data pipeline...${COLOR_RESET}\n"
	$(PYTHON) -m $(PROJECT).pipeline run $(filter-out $@,$(MAKECMDGOALS))

## Setup development database
db-setup:
	@printf "${COLOR_GREEN}Setting up database...${COLOR_RESET}\n"
	createdb palma_dev || true
	psql palma_dev -c "CREATE EXTENSION IF NOT EXISTS timescaledb;"
	alembic upgrade head
	@printf "${COLOR_GREEN}✓ Database setup complete${COLOR_RESET}\n"

## Reset database
db-reset:
	@printf "${COLOR_YELLOW}Resetting database...${COLOR_RESET}\n"
	dropdb palma_dev || true
	createdb palma_dev
	psql palma_dev -c "CREATE EXTENSION IF NOT EXISTS timescaledb;"
	alembic upgrade head
	@printf "${COLOR_GREEN}✓ Database reset complete${COLOR_RESET}\n"

## Load sample data
db-sample:
	@printf "${COLOR_GREEN}Loading sample data...${COLOR_RESET}\n"
	psql palma_dev < database/seeds/sites.sql
	@printf "${COLOR_GREEN}✓ Sample data loaded${COLOR_RESET}\n"

## Run database migrations
db-migrate:
	@printf "${COLOR_GREEN}Running migrations...${COLOR_RESET}\n"
	alembic upgrade head

## Create new migration
db-migration:
	@printf "${COLOR_GREEN}Creating new migration...${COLOR_RESET}\n"
	@read -p "Migration message: " msg; alembic revision --autogenerate -m "$$msg"

## Open database shell
db-shell:
	@printf "${COLOR_GREEN}Opening database shell...${COLOR_RESET}\n"
	psql palma_dev

## Build Docker image
docker-build:
	@printf "${COLOR_GREEN}Building Docker image...${COLOR_RESET}\n"
	docker build -t palma:latest .
	docker tag palma:latest palma:$(VERSION)
	@printf "${COLOR_GREEN}✓ Docker image built: palma:$(VERSION)${COLOR_RESET}\n"

## Run Docker container
docker-run:
	@printf "${COLOR_GREEN}Running Docker container...${COLOR_RESET}\n"
	docker run -p 8000:8000 -p 8501:8501 -v $$(pwd)/config:/etc/palma palma:latest

## Start Docker Compose stack
compose-up:
	@printf "${COLOR_GREEN}Starting Docker Compose stack...${COLOR_RESET}\n"
	docker-compose up -d
	@printf "${COLOR_GREEN}✓ Services started. Dashboard: http://localhost:8501 API: http://localhost:8000${COLOR_RESET}\n"

## Start Compose with all services
compose-up-all:
	@printf "${COLOR_GREEN}Starting full Docker Compose stack...${COLOR_RESET}\n"
	docker-compose --profile with-backup --profile with-proxy up -d

## Stop Docker Compose
compose-down:
	@printf "${COLOR_GREEN}Stopping Docker Compose...${COLOR_RESET}\n"
	docker-compose down

## Stop and remove volumes
compose-down-clean:
	@printf "${COLOR_YELLOW}Stopping and removing volumes...${COLOR_RESET}\n"
	docker-compose down -v

## View Docker logs
compose-logs:
	@printf "${COLOR_GREEN}Viewing logs...${COLOR_RESET}\n"
	docker-compose logs -f $(filter-out $@,$(MAKECMDGOALS))

## Run shell in container
docker-shell:
	@printf "${COLOR_GREEN}Opening shell in container...${COLOR_RESET}\n"
	docker run -it --entrypoint /bin/bash palma:latest

## Create virtual environment
venv:
	@printf "${COLOR_GREEN}Creating virtual environment...${COLOR_RESET}\n"
	$(PYTHON) -m venv .venv
	@printf "${COLOR_GREEN}✓ Virtual environment created. Run: source .venv/bin/activate${COLOR_RESET}\n"

## Update dependencies
deps-update:
	@printf "${COLOR_GREEN}Updating dependencies...${COLOR_RESET}\n"
	$(PIP) install --upgrade pip
	$(PIP) install --upgrade -r requirements.txt
	$(PIP) install --upgrade -r requirements-dev.txt

## Freeze dependencies
deps-freeze:
	@printf "${COLOR_GREEN}Freezing dependencies...${COLOR_RESET}\n"
	$(PIP) freeze > requirements.lock

## Run Jupyter lab
jupyter:
	@printf "${COLOR_GREEN}Starting Jupyter lab...${COLOR_RESET}\n"
	jupyter lab --ip=0.0.0.0 --port=8888 --no-browser

## Run pre-commit hooks
pre-commit:
	@printf "${COLOR_GREEN}Running pre-commit hooks...${COLOR_RESET}\n"
	pre-commit run --all-files

## Install pre-commit hooks
pre-commit-install:
	@printf "${COLOR_GREEN}Installing pre-commit hooks...${COLOR_RESET}\n"
	pre-commit install

## Show version
version:
	@printf "${COLOR_GREEN}PALMA version: ${VERSION}${COLOR_RESET}\n"

## Run all checks before commit
pr: check test
	@printf "${COLOR_GREEN}✓ Ready for pull request${COLOR_RESET}\n"

## Release new version (tag and push)
release:
	@printf "${COLOR_YELLOW}Releasing version ${VERSION}...${COLOR_RESET}\n"
	git tag -a v$(VERSION) -m "Release v$(VERSION)"
	git push origin main --tags
	@printf "${COLOR_GREEN}✓ Released v$(VERSION)${COLOR_RESET}\n"

## Create GitHub release (requires gh CLI)
release-gh:
	@printf "${COLOR_GREEN}Creating GitHub release...${COLOR_RESET}\n"
	gh release create v$(VERSION) --title "PALMA v$(VERSION)" --notes "Release version $(VERSION)"

## Initialize new site
site-init:
	@printf "${COLOR_GREEN}Initializing new monitoring site...${COLOR_RESET}\n"
	$(PYTHON) scripts/setup_site.py

## Validate sensors
sensors-validate:
	@printf "${COLOR_GREEN}Validating sensor network...${COLOR_RESET}\n"
	$(PYTHON) scripts/validate_sensors.py

## Generate report
report:
	@printf "${COLOR_GREEN}Generating report...${COLOR_RESET}\n"
	$(PYTHON) scripts/generate_report.py $(filter-out $@,$(MAKECMDGOALS))

## Export dataset
export:
	@printf "${COLOR_GREEN}Exporting dataset...${COLOR_RESET}\n"
	$(PYTHON) scripts/export_dataset.py $(filter-out $@,$(MAKECMDGOALS))

## Benchmark OHI
benchmark:
	@printf "${COLOR_GREEN}Running OHI benchmark...${COLOR_RESET}\n"
	$(PYTHON) scripts/benchmark_ohi.py

## Run all benchmarks
benchmark-all: benchmark
	@printf "${COLOR_GREEN}✓ All benchmarks complete${COLOR_RESET}\n"

## Check system health
doctor:
	@printf "${COLOR_GREEN}Checking system health...${COLOR_RESET}\n"
	$(PYTHON) -m $(PROJECT) doctor

## Run demo
demo:
	@printf "${COLOR_GREEN}Running PALMA demo...${COLOR_RESET}\n"
	$(PYTHON) -m $(PROJECT) demo --site draa_valley

## Print help for makefile
default: help

# Allow passing arguments to targets
%:
	@:
