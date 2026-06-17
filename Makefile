.PHONY: help install install-api install-web start-api start-web start-all dev stop clean test test-api migrate-up migrate-down migrate-create logs api-shell web-shell network-info

# Use virtual environment binaries if available
export PATH := $(CURDIR)/api/.venv/bin:$(PATH)

# Default target
help:
	@echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
	@echo "  📋 Electronic Patient Record - Development Commands"
	@echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
	@echo ""
	@echo "  📦 INSTALLATION COMMANDS:"
	@echo "     make install         Install all dependencies (API + Web)"
	@echo "     make install-api     Install API dependencies only"
	@echo "     make install-web     Install Web dependencies only"
	@echo ""
	@echo "  🚀 STARTUP COMMANDS:"
	@echo "     make dev             Start both apps in development mode"
	@echo "     make start-api       Start the API server (port 8000)"
	@echo "     make start-web       Start the Web application (port 3000)"
	@echo ""
	@echo "  🗄️  DATABASE COMMANDS:"
	@echo "     make migrate-up      Run database migrations"
	@echo "     make migrate-down    Rollback last migration"
	@echo "     make migrate-create  Create new migration (MSG='description')"
	@echo ""
	@echo "  🧪 TESTING COMMANDS:"
	@echo "     make test            Run all tests"
	@echo "     make test-api        Run API tests only"
	@echo ""
	@echo "  🛠️  UTILITY COMMANDS:"
	@echo "     make network-info    Show network IP for mobile access"
	@echo "     make clean           Clean build artifacts and dependencies"
	@echo "     make api-shell       Open Python shell in API directory"
	@echo "     make web-shell       Open Node shell in Web directory"
	@echo "     make help            Display this help message"
	@echo ""
	@echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
	@echo ""

# Installation targets
install: install-api install-web
	@echo ""
	@echo "✅ All dependencies installed successfully!"

install-api:
	@echo "📦 Installing API dependencies..."
	@cd api && pip install -r requirements.txt
	@echo "✅ API dependencies installed"

install-web:
	@echo "📦 Installing Web dependencies..."
	@cd web && pnpm install
	@echo "✅ Web dependencies installed"

# Development targets
dev:
	@echo "🚀 Starting development servers..."
	@echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
	@echo "Starting API and Web in parallel..."
	@echo ""
	@echo "Local Access:"
	@echo "  API:  http://localhost:8000"
	@echo "  Web:  http://localhost:3000"
	@echo "  Docs: http://localhost:8000/docs"
	@echo ""
	@echo "Network Access (for mobile devices):"
	@NETWORK_IP=$$(hostname -I | awk '{print $$1}'); \
	if [ -n "$$NETWORK_IP" ]; then \
		echo "  API:  http://$$NETWORK_IP:8000"; \
		echo "  Web:  http://$$NETWORK_IP:3000"; \
		echo "  Docs: http://$$NETWORK_IP:8000/docs"; \
		echo ""; \
		echo "⚠️  Update web/.env with: API_BASE_URL=http://$$NETWORK_IP:8000/api/v1"; \
	fi
	@echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
	@trap 'kill 0' INT; \
	(cd api && uvicorn app.main:app --reload --host 0.0.0.0 --port 8000) & \
	(cd web && pnpm dev --host 0.0.0.0 --port 3000) & \
	wait

start-api:
	@echo "🚀 Starting API Server..."
	@echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
	@echo "API:  http://localhost:8000"
	@echo "Docs: http://localhost:8000/docs"
	@echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
	@cd api && uvicorn app.main:app --reload --host 0.0.0.0 --port 8000

start-web:
	@echo "🚀 Starting Web Application..."
	@echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
	@echo "Web: http://localhost:3000"
	@echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
	@cd web && pnpm dev --host 0.0.0.0 --port 3000

# Database migration targets
migrate-up:
	@echo "🗄️  Running database migrations..."
	@cd api && alembic upgrade head
	@echo "✅ Migrations completed"

migrate-down:
	@echo "🗄️  Rolling back last migration..."
	@cd api && alembic downgrade -1
	@echo "✅ Rollback completed"

migrate-create:
	@echo "🗄️  Creating new migration..."
	@if [ -z "$(MSG)" ]; then \
		echo "❌ Error: Please provide a message with MSG='your message'"; \
		exit 1; \
	fi
	@cd api && alembic revision --autogenerate -m "$(MSG)"
	@echo "✅ Migration created"

# Testing targets
test: test-api
	@echo "✅ All tests completed"

test-api:
	@echo "🧪 Running API tests..."
	@cd api && python -m pytest -v
	@echo "✅ API tests completed"

# Utility targets
clean:
	@echo "🧹 Cleaning build artifacts and dependencies..."
	@echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
	@find . -type d -name "__pycache__" -exec rm -rf {} + 2>/dev/null || true
	@find . -type d -name "node_modules" -exec rm -rf {} + 2>/dev/null || true
	@find . -type d -name ".nuxt" -exec rm -rf {} + 2>/dev/null || true
	@find . -type d -name "dist" -exec rm -rf {} + 2>/dev/null || true
	@find . -type f -name "*.pyc" -delete 2>/dev/null || true
	@rm -rf api/.pytest_cache 2>/dev/null || true
	@rm -rf web/.output 2>/dev/null || true
	@echo "✅ Cleanup completed successfully"
	@echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"

api-shell:
	@echo "🐍 Opening Python shell in API directory..."
	@cd api && python

web-shell:
	@echo "📦 Opening Node shell in Web directory..."
	@cd web && pnpm exec node

network-info:
	@echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
	@echo "  📱 Network Information for Mobile Access"
	@echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
	@echo ""
	@NETWORK_IP=$$(hostname -I | awk '{print $$1}'); \
	if [ -n "$$NETWORK_IP" ]; then \
		echo "Your machine's network IP: $$NETWORK_IP"; \
		echo ""; \
		echo "Access URLs from mobile device:"; \
		echo "  Web App: http://$$NETWORK_IP:3000"; \
		echo "  API:     http://$$NETWORK_IP:8000"; \
		echo "  Docs:    http://$$NETWORK_IP:8000/docs"; \
		echo ""; \
		echo "📝 To enable mobile access:"; \
		echo "   1. Update web/.env with:"; \
		echo "      API_BASE_URL=http://$$NETWORK_IP:8000/api/v1"; \
		echo ""; \
		echo "   2. Restart the servers with: make dev"; \
		echo ""; \
		echo "   3. Ensure your mobile device is on the same WiFi network"; \
	else \
		echo "❌ Could not detect network IP address"; \
	fi
	@echo ""
	@echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
