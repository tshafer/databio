#!/bin/bash

# Databiologics Quick Start Script
# This script starts the application using stored project paths

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Function to print colored output
print_status() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

print_success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# Get the directory where this script is located
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CONFIG_FILE="$SCRIPT_DIR/.databio-config"

# Check if config file exists
if [ ! -f "$CONFIG_FILE" ]; then
    print_error "Configuration file not found: $CONFIG_FILE"
    print_error "Please run the setup script first: ./setup.sh <frontend_path> <backend_path>"
    exit 1
fi

# Load configuration
print_status "Loading configuration from $CONFIG_FILE"
source "$CONFIG_FILE"

# Validate that paths are set
if [ -z "$FRONTEND_PATH" ] || [ -z "$BACKEND_PATH" ]; then
    print_error "Invalid configuration: FRONTEND_PATH or BACKEND_PATH not set"
    exit 1
fi

print_status "Starting Databiologics with stored paths:"
print_status "  Frontend: $FRONTEND_PATH"
print_status "  Backend: $BACKEND_PATH"

# Change to the setup directory
cd "$SCRIPT_DIR"

# Start containers
print_status "Starting Docker containers..."
docker-compose up -d

# Wait for containers to fully start
print_status "Waiting for containers to start..."
sleep 10

# Wait for backend to be ready
print_status "Waiting for backend to be ready..."
for i in {1..30}; do
    if curl -s http://localhost:21001 >/dev/null 2>&1; then
        print_success "Backend is ready!"
        break
    fi
    if [ $i -eq 30 ]; then
        print_warning "Backend may not be fully ready yet, but continuing..."
    fi
    sleep 2
done

# Show status
print_status "Container status:"
docker-compose ps

echo ""
print_status "Application URLs:"
echo "  Frontend: http://localhost:3000"
echo "  Backend API: http://localhost:21001"
echo "  Database: localhost:5432"

echo ""
print_status "Application User Credentials:"
echo "  SuperAdmin Users (Password: 'Secret'):"
echo "    • luke@databiologics.com"
echo "    • leah@databiologics.com"
echo "    • christina@databiologics.com"
echo "    • brent@databiologics.com"
echo "    • jocelyn@databiologics.com"
echo "    • tiffany@databiologics.com"
echo ""
echo "  Test User (Password: 'DataSecret'):"
echo "    • kate@example.com"
echo ""
echo "  Development Bypass Token: dataBiologicsDEVteam"
echo ""
print_status "Database Credentials:"
echo "  Database User: databiologics"
echo "  Database Password: databiologics123"
echo "  Database Name: databiologics"
echo "  Auth Database Password: dev"

echo ""
print_status "Useful commands:"
echo "  View logs: docker-compose logs -f [service_name]"
echo "  Stop all: docker-compose down"
echo "  Restart: docker-compose restart [service_name]"
echo "  Shell access: docker-compose exec [service_name] sh"

print_success "Databiologics started successfully!"

# Wait additional time before opening browser
print_status "Waiting 30 seconds before opening browser..."
sleep 30

# Open browser to frontend
print_status "Opening frontend in browser..."
if command -v open >/dev/null 2>&1; then
    # macOS
    open http://localhost:3000
elif command -v xdg-open >/dev/null 2>&1; then
    # Linux
    xdg-open http://localhost:3000
elif command -v start >/dev/null 2>&1; then
    # Windows
    start http://localhost:3000
else
    print_status "Could not auto-open browser. Please visit http://localhost:3000"
fi
