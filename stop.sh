#!/bin/bash

# Databiologics Stop Script
# This script stops all Databiologics containers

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

# Get the directory where this script is located
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Change to the setup directory
cd "$SCRIPT_DIR"

print_status "Stopping Databiologics containers..."
docker-compose down

print_success "Databiologics stopped successfully!"
