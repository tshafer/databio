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

print_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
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

# Clean up any stale PID files that might cause restart loops
print_status "Cleaning up stale PID files..."
docker-compose exec backend rm -f /app/applications/data_biologics/tmp/pids/server.pid 2>/dev/null || true

# Restart backend to ensure clean start
print_status "Restarting backend to ensure clean start..."
docker-compose restart backend

# Check if database setup is needed
if [ ! -f ".database_setup_complete" ]; then
    print_warning "Database setup not completed. Please run ./setup.sh first."
    print_status "This will run migrations and set up the database for the first time."
    exit 1
fi

# Wait for Keratin AuthN to be ready
print_status "Waiting for Keratin AuthN to be ready..."
for i in {1..30}; do
    if curl -s http://localhost:21001/session >/dev/null 2>&1; then
        print_success "Keratin AuthN is ready!"
        break
    fi
    if [ $i -eq 30 ]; then
        print_error "Keratin AuthN failed to start properly. Checking logs..."
        docker-compose logs keratin_auth --tail=20
        print_error "Please check the Keratin logs above."
        exit 1
    fi
    sleep 2
done

# Wait for backend to be ready
print_status "Waiting for backend to be ready..."
for i in {1..30}; do
    if curl -s http://localhost:21003/health_check >/dev/null 2>&1; then
        print_success "Backend is ready!"
        break
    fi
    if [ $i -eq 30 ]; then
        print_error "Backend failed to start properly. Checking logs..."
        docker-compose logs backend --tail=20
        print_error "Please check the backend logs above and try running ./setup.sh first if this is the first time."
        exit 1
    fi
    sleep 2
done

# Show status
print_status "Container status:"
docker-compose ps

echo ""
print_status "🎯 Application URLs & Access:"
echo ""
echo "  📱 UI Modules (Frontend Applications):"
echo "    • Impact Dashboard:    http://localhost:3000  ✅ Staff, SuperAdmin, InsightsUser"
echo "    • Super Admin:         http://localhost:3001  ✅ SuperAdmin, Staff"
echo "    • Patient Portal:      http://localhost:3002  ✅ Patient only"
echo "    • Access Management:   http://localhost:3003  ✅ AccessUser, Staff, SuperAdmin"
echo ""
echo "  🔧 Backend Services:"
echo "    • Rails API:           http://localhost:21003 (Main API)"
echo "    • Keratin AuthN:       http://localhost:21001 (Public Auth)"
echo "    • Keratin Admin API:   http://localhost:21002 (Admin Auth)"
echo ""
echo "  🗄️  Infrastructure:"
echo "    • PostgreSQL:          localhost:5432"
echo "    • Redis:               localhost:6379"

echo ""
print_status "Application User Credentials:"
echo "  Provider Users (Password: 'Secret'):"
echo "    • provider1@example.com"
echo "    • provider2@example.com"
echo "    • provider3@example.com"
echo "    • provider4@example.com"
echo "    • medicalassistant@example.com"
echo ""
echo "  Patient Users (Password: 'Secret'):"
echo "    • patient1@example.com"
echo "    • patient2@example.com"
echo "    • patient3@example.com"
echo "    • patient4@example.com"
echo ""
echo "  Test Users (Password: 'DataSecret'):"
echo "    • kate@example.com"
echo "    • dorothy@example.com"
echo "    • mary@example.com"
echo "    • marty@example.com"
echo ""

echo "  VP AuthN Users (Password: 'DataSecret'):"
echo "    • kate@vesselpartners.com"
echo "    • dorothy@vesselpartners.com"
echo "    • mary@vesselpartners.com"
echo "    • marty@vesselpartners.com"
echo ""
echo "  Development Bypass Token: dataBiologicsDEVteam"
echo ""
print_status "Database Credentials:"
echo "  Database User: databiologics"
echo "  Database Password: databiologics123"
echo "  Database Name: databiologics"
echo "  Auth Database Password: dev"
echo ""
print_status "Keratin AuthN Credentials:"
echo "  Admin Username: admin"
echo "  Admin Password: admin123"
echo "  Public URL: http://localhost:21001"
echo "  Admin API URL: http://localhost:21002"

echo ""
print_status "Useful commands:"
echo "  View logs: docker-compose logs -f [service_name]"
echo "  Stop all: docker-compose down"
echo "  Restart: docker-compose restart [service_name]"
echo "  Shell access: docker-compose exec [service_name] sh"

print_success "Databiologics started successfully!"

echo ""
print_status "Note: Database migrations are only run during initial setup (./setup.sh)."
print_status "🚀 Quick Start Guide by User Role:"
echo ""
echo "  🏥 Staff Users (Provider/Medical):"
echo "    • Impact Dashboard          http://localhost:3000"
echo "      Login: provider1@example.com / Secret"
echo "      Login: provider2@example.com / Secret"
echo "      Login: medicalassistant@example.com / Secret"
echo ""
echo "  🏥 Patient Users:"
echo "    • Patient Portal            http://localhost:3002"
echo "      Login: patient1@example.com / Secret"
echo "      Login: patient2@example.com / Secret"
echo ""
echo "  ⚠️  Special Access (No users currently assigned):"
echo "    • Super Admin               http://localhost:3001 (requires SuperAdmin role)"
echo "    • Access Management         http://localhost:3003 (requires AccessUser role)"
echo ""
print_status "📚 For complete documentation:"
echo "  • README.md - Setup and usage instructions"
echo "  • QUICK_START.md - Quick reference guide"
echo "  • URLS_AND_CREDENTIALS.md - Complete reference"

print_status "If you need to run migrations manually, use:"
print_status "  docker-compose exec backend sh"
print_status "  cd /app/applications/data_biologics"
print_status "  bundle exec rails db:migrate RAILS_ENV=development"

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
