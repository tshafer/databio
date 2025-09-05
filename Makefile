# Databiologics Docker Setup Makefile
# Provides convenient commands for managing the Docker environment

.PHONY: help setup start stop restart logs clean destroy status

# Default target
help:
	@echo "Databiologics Docker Setup"
	@echo ""
	@echo "Available commands:"
	@echo "  setup     - Run the initial setup (requires frontend and backend paths)"
	@echo "  start     - Start all containers"
	@echo "  stop      - Stop all containers"
	@echo "  restart   - Restart all containers"
	@echo "  logs      - Show logs for all containers"
	@echo "  status    - Show container status"
	@echo "  clean     - Stop and remove all containers, networks, and volumes"
	@echo "  destroy   - Complete cleanup: containers, networks, volumes, and images"
	@echo "  help      - Show this help message"
	@echo ""
	@echo "Usage examples:"
	@echo "  make setup FRONTEND=/path/to/ui BACKEND=/path/to/api"
	@echo "  make start"
	@echo "  make logs"

# Setup target (requires FRONTEND and BACKEND variables)
setup:
ifndef FRONTEND
	@echo "Error: FRONTEND path not specified"
	@echo "Usage: make setup FRONTEND=/path/to/ui BACKEND=/path/to/api"
	@exit 1
endif
ifndef BACKEND
	@echo "Error: BACKEND path not specified"
	@echo "Usage: make setup FRONTEND=/path/to/ui BACKEND=/path/to/api"
	@exit 1
endif
	@echo "Running setup with frontend: $(FRONTEND) and backend: $(BACKEND)"
	@./setup.sh "$(FRONTEND)" "$(BACKEND)"

# Start all containers
start:
	@echo "Starting all containers..."
	@docker-compose up -d
	@echo "Containers started!"

# Stop all containers
stop:
	@echo "Stopping all containers..."
	@docker-compose down
	@echo "Containers stopped!"

# Restart all containers
restart: stop start

# Show logs for all containers
logs:
	@docker-compose logs -f

# Show container status
status:
	@echo "Container status:"
	@docker-compose ps
	@echo ""
	@echo "Application URLs:"
	@echo "  Frontend: http://localhost:3000"
	@echo "  Backend API: http://localhost:3001"
	@echo "  Database: localhost:5432"

# Clean up everything
clean:
	@echo "Cleaning up containers, networks, and volumes..."
	@docker-compose down -v --remove-orphans
	@echo "Cleanup complete!"

# Complete destruction - removes everything including images
destroy:
	@echo "DESTROYING all Databiologics resources..."
	@echo "This will remove containers, networks, volumes, and images!"
	@echo "Are you sure? This action cannot be undone."
	@read -p "Type 'yes' to confirm: " confirm && [ "$$confirm" = "yes" ] || (echo "Destroy cancelled." && exit 1)
	@echo "Stopping and removing containers..."
	@docker-compose down -v --remove-orphans
	@echo "Removing Databiologics images..."
	@docker images | grep databiologics | awk '{print $$3}' | xargs -r docker rmi -f
	@echo "Removing unused Docker resources..."
	@docker system prune -f
	@echo "Destroy complete! All Databiologics resources have been removed."

# Development helpers
dev-logs:
	@docker-compose logs -f frontend backend

db-logs:
	@docker-compose logs -f db

shell-frontend:
	@docker-compose exec frontend sh

shell-backend:
	@docker-compose exec backend sh

shell-db:
	@docker-compose exec db psql -U databiologics -d databiologics
