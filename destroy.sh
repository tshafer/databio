#!/bin/bash

# Databiologics Destroy Script
# This script completely removes all Databiologics Docker resources
# WARNING: This will remove containers, networks, volumes, and images!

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

print_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# Get the directory where this script is located
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Change to the setup directory
cd "$SCRIPT_DIR"

echo -e "${RED}"
echo "╔══════════════════════════════════════════════════════════════╗"
echo "║                    DESTROY COMMAND                          ║"
echo "║                                                              ║"
echo "║  WARNING: This will completely remove ALL Databiologics     ║"
echo "║  Docker resources including:                                ║"
echo "║  • Containers                                                ║"
echo "║  • Networks                                                  ║"
echo "║  • Volumes (including database data)                        ║"
echo "║  • Images                                                    ║"
echo "║  • Unused Docker resources                                   ║"
echo "║                                                              ║"
echo "║  This action CANNOT be undone!                              ║"
echo "╚══════════════════════════════════════════════════════════════╝"
echo -e "${NC}"

# Confirmation prompt
print_warning "Are you absolutely sure you want to destroy all Databiologics resources?"
echo ""
read -p "Type 'DESTROY' to confirm (case sensitive): " confirm

if [ "$confirm" != "DESTROY" ]; then
    print_status "Destroy cancelled. No resources were removed."
    exit 0
fi

echo ""
print_status "Starting complete destruction of Databiologics resources..."

# Step 1: Stop and remove containers
print_status "Step 1: Stopping and removing containers..."
if docker-compose ps -q >/dev/null 2>&1; then
    docker-compose down -v --remove-orphans
    print_success "Containers stopped and removed"
else
    print_status "No running containers found"
fi

# Step 2: Remove Databiologics images
print_status "Step 2: Removing Databiologics images..."
if docker images | grep -q databiologics; then
    docker images | grep databiologics | awk '{print $3}' | xargs -r docker rmi -f
    print_success "Databiologics images removed"
else
    print_status "No Databiologics images found"
fi

# Step 3: Remove any remaining containers with databiologics in the name
print_status "Step 3: Removing any remaining Databiologics containers..."
if docker ps -a --format "table {{.Names}}" | grep -q databiologics; then
    docker ps -a --format "table {{.Names}}" | grep databiologics | xargs -r docker rm -f
    print_success "Remaining containers removed"
else
    print_status "No remaining containers found"
fi

# Step 4: Remove Databiologics volumes
print_status "Step 4: Removing Databiologics volumes..."
if docker volume ls | grep -q databiologics; then
    docker volume ls | grep databiologics | awk '{print $2}' | xargs -r docker volume rm
    print_success "Databiologics volumes removed"
else
    print_status "No Databiologics volumes found"
fi

# Step 5: Remove Databiologics networks
print_status "Step 5: Removing Databiologics networks..."
if docker network ls | grep -q databiologics; then
    docker network ls | grep databiologics | awk '{print $1}' | xargs -r docker network rm
    print_success "Databiologics networks removed"
else
    print_status "No Databiologics networks found"
fi

# Step 6: Clean up unused Docker resources
print_status "Step 6: Cleaning up unused Docker resources..."
docker system prune -f
print_success "Unused Docker resources cleaned up"

# Step 7: Remove configuration file if it exists
print_status "Step 7: Removing configuration file..."
if [ -f ".databio-config" ]; then
    rm -f .databio-config
    print_success "Configuration file removed"
else
    print_status "No configuration file found"
fi

echo ""
print_success "╔══════════════════════════════════════════════════════════════╗"
print_success "║                    DESTROY COMPLETE                         ║"
print_success "║                                                              ║"
print_success "║  All Databiologics resources have been completely removed!  ║"
print_success "║  You can now run './setup.sh' to start fresh.              ║"
print_success "╚══════════════════════════════════════════════════════════════╝"
echo ""

print_status "To start fresh, run:"
echo "  ./setup.sh <frontend_path> <backend_path>"
echo ""
