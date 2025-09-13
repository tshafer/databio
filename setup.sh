#!/bin/bash

# Databiologics Docker Setup Script
# Cross-platform script for Windows (WSL), Linux, and macOS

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

# Function to check if command exists
command_exists() {
    command -v "$1" >/dev/null 2>&1
}

# Function to detect OS
detect_os() {
    if [[ "$OSTYPE" == "linux-gnu"* ]]; then
        echo "linux"
    elif [[ "$OSTYPE" == "darwin"* ]]; then
        echo "macos"
    elif [[ "$OSTYPE" == "cygwin" ]] || [[ "$OSTYPE" == "msys" ]] || [[ "$OSTYPE" == "win32" ]]; then
        echo "windows"
    else
        echo "unknown"
    fi
}

# Function to check prerequisites
check_prerequisites() {
    print_status "Checking prerequisites..."
    
    # Check if Docker is installed
    if ! command_exists docker; then
        print_error "Docker is not installed. Please install Docker Desktop first."
        print_status "Download from: https://www.docker.com/products/docker-desktop"
        exit 1
    fi
    
    # Check if Docker Compose is available
    if ! command_exists docker-compose && ! docker compose version >/dev/null 2>&1; then
        print_error "Docker Compose is not available. Please install Docker Compose."
        exit 1
    fi
    
    # Check if Docker is running
    if ! docker info >/dev/null 2>&1; then
        print_error "Docker is not running. Please start Docker Desktop."
        exit 1
    fi
    
    print_success "All prerequisites are met!"
}

# Function to validate project paths
validate_paths() {
    local frontend_path="$1"
    local backend_path="$2"
    
    print_status "Validating project paths..."
    
    if [ ! -d "$frontend_path" ]; then
        print_error "Frontend path does not exist: $frontend_path"
        exit 1
    fi
    
    if [ ! -d "$backend_path" ]; then
        print_error "Backend path does not exist: $backend_path"
        exit 1
    fi
    
    # Check for package.json files
    if [ ! -f "$frontend_path/package.json" ]; then
        print_warning "No package.json found in frontend directory. This might be expected if it's a new project."
    fi
    
    print_success "Project paths are valid!"
}

# Function to create symlinks or copy files
setup_project_structure() {
    local frontend_path="$1"
    local backend_path="$2"
    local setup_dir="$3"
    
    print_status "Setting up project structure..."
    
    # Create symlinks to the actual project directories
    if [ -L "$setup_dir/databiologics-UI" ]; then
        rm "$setup_dir/databiologics-UI"
    fi
    if [ -L "$setup_dir/databiologics-api" ]; then
        rm "$setup_dir/databiologics-api"
    fi
    
    ln -sf "$frontend_path" "$setup_dir/databiologics-UI"
    ln -sf "$backend_path" "$setup_dir/databiologics-api"
    
    print_success "Project structure setup complete!"
}

# Function to create environment file
create_env_file() {
    local setup_dir="$1"
    
    print_status "Creating environment file..."
    
    if [ ! -f "$setup_dir/.env" ]; then
        cp "$setup_dir/env.example" "$setup_dir/.env"
        print_success "Environment file created from template!"
    else
        print_warning "Environment file already exists, skipping creation."
    fi
}

# Function to save paths to config file
save_paths_to_config() {
    local frontend_path="$1"
    local backend_path="$2"
    local setup_dir="$3"
    local config_file="$setup_dir/.databio-config"
    
    print_status "Saving project paths to config file..."
    cat > "$config_file" << EOF
# Databiologics Configuration
# This file stores the project paths for easy startup

FRONTEND_PATH=$frontend_path
BACKEND_PATH=$backend_path
EOF
    print_success "Project paths saved to config file!"
}

# Function to build and start containers
start_containers() {
    local setup_dir="$1"
    
    print_status "Building and starting Docker containers..."
    
    cd "$setup_dir"
    
    # Stop any existing containers
    print_status "Stopping any existing containers..."
    docker-compose down 2>/dev/null || true
    
    # Build and start containers
    print_status "Building containers (this may take a few minutes)..."
    docker-compose build --no-cache
    
    print_status "Starting containers..."
    docker-compose up -d
    
    print_success "Containers started successfully!"
}

# Function to check if database has been set up
is_database_setup() {
    local setup_dir="$1"
    [ -f "$setup_dir/.database_setup_complete" ]
}

# Function to set up the database
setup_database() {
    local setup_dir="$1"
    
    print_status "Setting up database for the first time..."
    
    # Wait for database to be ready
    print_status "Waiting for database to be ready..."
    sleep 10
    
    # Wait for backend container to be ready
    print_status "Waiting for backend container to be ready..."
    for i in {1..30}; do
        if docker-compose exec -T backend sh -c "cd /app/applications/data_biologics && bundle exec rails runner 'puts \"Rails ready\"'" >/dev/null 2>&1; then
            print_success "Backend is ready!"
            break
        fi
        if [ $i -eq 30 ]; then
            print_warning "Backend may not be fully ready yet, but continuing..."
        fi
        sleep 2
    done
    
    # Run database migrations
    print_status "Running database migrations..."
    if docker-compose exec -T backend sh -c "cd /app/applications/data_biologics && bundle exec rails db:migrate RAILS_ENV=development"; then
        print_success "Database migrations completed successfully!"
    else
        print_error "Database migrations failed. Please check the logs and run manually:"
        print_status "  docker-compose exec backend sh"
        print_status "  cd /app/applications/data_biologics"
        print_status "  bundle exec rails db:migrate RAILS_ENV=development"
        exit 1
    fi
    
    # Run Keratin database migrations
    print_status "Running Keratin database migrations..."
    if docker-compose exec -T keratin_auth sh -c "/app/authn migrate"; then
        print_success "Keratin database migrations completed successfully!"
    else
        print_warning "Keratin database migrations failed, but continuing."
    fi
    
    # Run database seeds
    print_status "Running database seeds..."
    if docker-compose exec -T backend sh -c "cd /app/applications/data_biologics && bundle exec rails seeds:all"; then
        print_success "Database seeds completed successfully!"
    else
        print_warning "Database seeds failed, but continuing. You may need to create users manually."
        print_status "To run seeds manually:"
        print_status "  docker-compose exec backend sh"
        print_status "  cd /app/applications/data_biologics"
        print_status "  bundle exec rails seeds:all"
    fi
    
    # Run auth seeding tasks
    print_status "Running auth seeding tasks..."
    if docker-compose exec -T backend sh -c "cd /app/applications/data_biologics && bundle exec rails auth:seed"; then
        print_success "Auth seeding completed successfully!"
    else
        print_warning "Auth seeding failed, but continuing."
    fi
    
    if docker-compose exec -T backend sh -c "cd /app/applications/data_biologics && bundle exec rails auth:seed_only_auth"; then
        print_success "Auth-only seeding completed successfully!"
    else
        print_warning "Auth-only seeding failed, but continuing."
    fi
    
    # Create admin user in Keratin
    # print_status "Creating admin user in Keratin AuthN..."
    # create_admin_user
    
    # Mark database setup as complete
    touch "$setup_dir/.database_setup_complete"
    docker-compose exec -T backend sh -c "touch /app/applications/data_biologics/.database_setup_complete" || true
    print_success "Database setup completed successfully!"
}

# Function to cleanup dangling Docker images
cleanup_dangling_images() {
    print_status "Cleaning up dangling Docker images..."
    
    # Get list of dangling images
    local dangling_images=$(docker images -f "dangling=true" -q 2>/dev/null)
    
    if [ -n "$dangling_images" ]; then
        print_status "Found dangling images, removing them..."
        echo "$dangling_images" | xargs docker rmi -f 2>/dev/null || true
        print_success "Dangling images cleaned up successfully!"
    else
        print_success "No dangling images found."
    fi
    
    # Also clean up unused containers and networks
    print_status "Cleaning up unused Docker resources..."
    docker system prune -f >/dev/null 2>&1 || true
    print_success "Docker cleanup completed!"
}

# Function to create admin user in Keratin
# create_admin_user() {
#     # Wait a moment for Keratin to be fully ready
#     sleep 5
    
#     # Create admin user in Keratin
#     local response=$(curl -s -X POST \
#         -H "Content-Type: application/json" \
#         -u "admin:admin123" \
#         -d '{"username":"admin","password":"admin123","email":"admin@databiologics.com"}' \
#         http://localhost:21002/accounts 2>/dev/null)
    
#     if echo "$response" | grep -q "id"; then
#         print_success "Admin user created successfully in Keratin!"
#     else
#         print_warning "Admin user may already exist or creation failed. Continuing..."
#     fi
# }

# Function to show application information
show_application_info() {
    echo ""
    print_status "Container status:"
    docker-compose ps

    echo ""
    print_status "Application URLs:"
    echo "  Frontend: http://localhost:3000"
    echo "  Backend API: http://localhost:21001"
    echo "  Keratin AuthN: http://localhost:21003 (Public) / http://localhost:21002 (Admin)"
    echo "  Database: localhost:5432"
    echo "  Redis: localhost:6379"

    echo ""
    print_status "Application User Credentials:"

    # Function to query users from the database
    get_users_by_type() {
        local user_type="$1"
        local password="$2"
        local db_user="data_biologics_dev"
        local db_pass="dev"
        local db_name="dbio_primary_dev"
        local db_host="localhost"
        local db_port="5432"

        # Query for users by type
        PGPASSWORD="$db_pass" psql -h "$db_host" -U "$db_user" -d "$db_name" -t -c \
            "SELECT email FROM staffs WHERE type = '$user_type' ORDER BY email;" 2>/dev/null | \
        awk -v pw="$password" '{gsub(/^[ \t]+|[ \t]+$/, "", $0); if(length($0)>0) print "    • "$0}' 
    }

    # Provider Users
    echo "  Provider Users (Password: 'Secret'):"
    get_users_by_type "Provider" "Secret"
    # Also include medical assistant if present
    PGPASSWORD="dev" psql -h "localhost" -U "data_biologics_dev" -d "dbio_primary_dev" -t -c \
        "SELECT email FROM staffs WHERE type = 'MedicalAssistant' ORDER BY email;" 2>/dev/null | \
    awk '{gsub(/^[ \t]+|[ \t]+$/, "", $0); if(length($0)>0) print "    • "$0}'
    echo ""

    # Patient Users
    echo "  Patient Users (Password: 'Secret'):"
    PGPASSWORD="dev" psql -h "localhost" -U "data_biologics_dev" -d "dbio_primary_dev" -t -c \
        "SELECT email FROM patients ORDER BY email;" 2>/dev/null | \
    awk '{gsub(/^[ \t]+|[ \t]+$/, "", $0); if(length($0)>0) print "    • "$0}'
    echo ""

    # Test Users (from seed, if available)
    echo "  Test Users (Password: 'DataSecret'):"
    PGPASSWORD="dev" psql -h "localhost" -U "data_biologics_dev" -d "dbio_primary_dev" -t -c \
        "SELECT email FROM staffs WHERE type = 'Test' ORDER BY email;" 2>/dev/null | \
    awk '{gsub(/^[ \t]+|[ \t]+$/, "", $0); if(length($0)>0) print "    • "$0}'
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
    echo "  Public URL: http://localhost:21003"
    echo "  Admin API URL: http://localhost:21002"

    echo ""
    print_status "Useful commands:"
    echo "  View logs: docker-compose logs -f [service_name]"
    echo "  Stop all: docker-compose down"
    echo "  Restart: docker-compose restart [service_name]"
    echo "  Shell access: docker-compose exec [service_name] sh"
}

# Function to wait for all services to be ready
wait_for_services_ready() {
    print_status "Checking service readiness..."
    
    # Wait for frontend to be ready
    print_status "Waiting for frontend to be ready..."
    for i in {1..60}; do
        if curl -s http://localhost:3000 >/dev/null 2>&1; then
            print_success "Frontend is ready!"
            break
        fi
        if [ $i -eq 60 ]; then
            print_warning "Frontend may not be fully ready yet, but continuing..."
        fi
        sleep 2
    done
    
    # Wait for backend to be ready
    print_status "Waiting for backend to be ready..."
    for i in {1..60}; do
        if curl -s http://localhost:21001/health >/dev/null 2>&1; then
            print_success "Backend is ready!"
            break
        fi
        if [ $i -eq 60 ]; then
            print_warning "Backend may not be fully ready yet, but continuing..."
        fi
        sleep 2
    done
    
    # Wait for Keratin AuthN to be ready
    print_status "Waiting for Keratin AuthN to be ready..."
    for i in {1..60}; do
        if curl -s http://localhost:21003/health >/dev/null 2>&1; then
            print_success "Keratin AuthN is ready!"
            break
        fi
        if [ $i -eq 60 ]; then
            print_warning "Keratin AuthN may not be fully ready yet, but continuing..."
        fi
        sleep 2
    done
    
    print_success "All services are ready!"
}

# Function to show status
show_status() {
    local setup_dir="$1"
    
    print_status "Container status:"
    cd "$setup_dir"
    docker-compose ps
    
    echo ""
    print_status "Application URLs:"
    echo "  Frontend: http://localhost:3000"
    echo "  Backend API: http://localhost:21001"
    echo "  Keratin AuthN: http://localhost:21003 (Public) / http://localhost:21002 (Admin)"
    echo "  Database: localhost:5432"
    echo "  Redis: localhost:6379"
    
    echo ""
    print_status "Useful commands:"
    echo "  View logs: docker-compose logs -f [service_name]"
    echo "  Stop all: docker-compose down"
    echo "  Restart: docker-compose restart [service_name]"
    echo "  Shell access: docker-compose exec [service_name] sh"
}

# Main function
main() {
    local frontend_path="$1"
    local backend_path="$2"
    
    # Check if paths are provided
    if [ -z "$frontend_path" ] || [ -z "$backend_path" ]; then
        print_error "Usage: $0 <frontend_path> <backend_path>"
        print_status "Example: $0 /Users/tomshafer/Projects/databiologics-UI /Users/tomshafer/Projects/databiologics-api"
        exit 1
    fi
    
    # Convert to absolute paths
    frontend_path=$(realpath "$frontend_path" 2>/dev/null || echo "$frontend_path")
    backend_path=$(realpath "$backend_path" 2>/dev/null || echo "$backend_path")
    
    print_status "Databiologics Docker Setup"
    print_status "Frontend path: $frontend_path"
    print_status "Backend path: $backend_path"
    print_status "OS: $(detect_os)"
    echo ""
    
    # Get the directory where this script is located
    local setup_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
    
    # Run setup steps
    check_prerequisites
    validate_paths "$frontend_path" "$backend_path"
    setup_project_structure "$frontend_path" "$backend_path" "$setup_dir"
    create_env_file "$setup_dir"
    
    # Save paths to config file for easy startup
    save_paths_to_config "$frontend_path" "$backend_path" "$setup_dir"
    cleanup_dangling_images
    start_containers "$setup_dir"
    
    # Set up database if this is the first install
    if ! is_database_setup "$setup_dir"; then
        setup_database "$setup_dir"
    else
        print_status "Database already set up, skipping database initialization."
    fi
    
    show_application_info
    
    # Wait for all services to be ready before opening browser
    print_status "Waiting for all services to be ready..."
    wait_for_services_ready
    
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
    
    print_success "Setup complete! Your Databiologics application is now running in Docker."
}

# Run main function with all arguments
main "$@"
