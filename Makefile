.PHONY: \
	help \
	run-db \
	run-zitadel-db \
	run-redis \
	run-zitadel \
	run-graphql-api \
	run-export-api \
	build \
	test \
	check \
	clippy \
	format \
	check-format \
	check-all \
	migration \
	coverage \
	docker-dev-build \
	docker-dev-up \
	docker-dev-down

CARGO_VERSION := $(shell grep '^version' Cargo.toml | sed -E 's/version *= *"([^"]+)"/\1/')
MAJOR        := $(word 1,$(subst ., ,$(CARGO_VERSION)))
MINOR        := $(word 2,$(subst ., ,$(CARGO_VERSION)))

DATE = $(shell date +"%Y%m%d")

help:
	@echo "Available targets:"
	@echo "  help              Show this help"
	@echo ""
	@echo "  Docker (development):"
	@echo "  docker-dev-build  Build development containers"
	@echo "  docker-dev-up     Start all development services"
	@echo "  docker-dev-down   Stop all development services"
	@echo ""
	@echo "  Infrastructure (docker):"
	@echo "  run-db            Start PostgreSQL"
	@echo "  run-zitadel-db    Start Zitadel PostgreSQL"
	@echo "  run-redis         Start Redis"
	@echo "  run-zitadel       Start Zitadel"
	@echo ""
	@echo "  Application (cargo):"
	@echo "  run-graphql-api   Run GraphQL API"
	@echo "  run-export-api    Run export API"
	@echo "  build             Build the workspace"
	@echo ""
	@echo "  Quality:"
	@echo "  test              Run tests"
	@echo "  coverage          Run test coverage (cargo llvm-cov)"
	@echo "  check             Run cargo check"
	@echo "  clippy            Lint with cargo clippy"
	@echo "  format            Format code with cargo fmt"
	@echo "  check-format      Check formatting"
	@echo "  check-all         Run tests, clippy, and formatting checks"
	@echo ""
	@echo "  Other:"
	@echo "  migration         Create a database migration"

run-db:
	docker compose up db

run-zitadel-db:
	docker compose up zitadel-db

run-redis:
	docker compose up redis

run-zitadel:
	docker compose up zitadel

run-graphql-api: build
	RUST_BACKTRACE=1 cargo run init

run-export-api: build
	RUST_BACKTRACE=1 cargo run start export-api

build:
	cargo build -vv

test:
	cargo test --workspace

coverage:
	cargo llvm-cov --workspace --all-features --html --output-dir ./coverage

check:
	cargo check --workspace

clippy:
	cargo clippy --all --all-targets --all-features -- -D warnings

format:
	cargo fmt --all --

check-format:
	cargo fmt --all -- --check

check-all: test check clippy check-format

migration:
	@new_minor=$$(expr $(MINOR) + 1); \
	new_version="$(MAJOR).$$new_minor.0"; \
	dir="thoth-api/migrations/$(DATE)_v$$new_version"; \
	mkdir -p $$dir; \
	touch $$dir/up.sql; \
	touch $$dir/down.sql;

docker-dev-build:
	docker compose -f docker-compose.dev.yml build

docker-dev-up:
	docker compose -f docker-compose.dev.yml up

docker-dev-down:
	docker compose -f docker-compose.dev.yml down

