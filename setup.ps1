# Databiologics Docker Setup Script for Windows PowerShell
# This script sets up the Docker environment for the Databiologics project

param(
    [Parameter(Mandatory=$true)]
    [string]$FrontendPath,
    
    [Parameter(Mandatory=$true)]
    [string]$BackendPath
)

# Function to write colored output
function Write-Status {
    param([string]$Message)
    Write-Host "[INFO] $Message" -ForegroundColor Blue
}

function Write-Success {
    param([string]$Message)
    Write-Host "[SUCCESS] $Message" -ForegroundColor Green
}

function Write-Warning {
    param([string]$Message)
    Write-Host "[WARNING] $Message" -ForegroundColor Yellow
}

function Write-Error {
    param([string]$Message)
    Write-Host "[ERROR] $Message" -ForegroundColor Red
}

# Function to check if command exists
function Test-Command {
    param([string]$Command)
    try {
        Get-Command $Command -ErrorAction Stop | Out-Null
        return $true
    }
    catch {
        return $false
    }
}

Write-Status "Databiologics Docker Setup"
Write-Status "Frontend path: $FrontendPath"
Write-Status "Backend path: $BackendPath"
Write-Status "OS: Windows PowerShell"
Write-Host ""

# Check if Docker is installed
if (-not (Test-Command "docker")) {
    Write-Error "Docker is not installed. Please install Docker Desktop first."
    Write-Status "Download from: https://www.docker.com/products/docker-desktop"
    exit 1
}

# Check if Docker is running
try {
    docker info | Out-Null
    Write-Success "Docker is installed and running!"
}
catch {
    Write-Error "Docker is not running. Please start Docker Desktop."
    exit 1
}

# Validate paths
if (-not (Test-Path $FrontendPath)) {
    Write-Error "Frontend path does not exist: $FrontendPath"
    exit 1
}

if (-not (Test-Path $BackendPath)) {
    Write-Error "Backend path does not exist: $BackendPath"
    exit 1
}

Write-Success "Project paths are valid!"

# Get the directory where this script is located
$SetupDir = Split-Path -Parent $MyInvocation.MyCommand.Path

# Setup project structure
Write-Status "Setting up project structure..."

# Remove existing links/directories
if (Test-Path "$SetupDir\databiologics-UI") {
    Remove-Item "$SetupDir\databiologics-UI" -Recurse -Force
}
if (Test-Path "$SetupDir\databiologics-api") {
    Remove-Item "$SetupDir\databiologics-api" -Recurse -Force
}

# Create symbolic links
try {
    New-Item -ItemType SymbolicLink -Path "$SetupDir\databiologics-UI" -Target $FrontendPath | Out-Null
    New-Item -ItemType SymbolicLink -Path "$SetupDir\databiologics-api" -Target $BackendPath | Out-Null
    Write-Success "Symbolic links created successfully!"
}
catch {
    Write-Warning "Could not create symbolic links. Copying directories instead..."
    Copy-Item -Path $FrontendPath -Destination "$SetupDir\databiologics-UI" -Recurse -Force
    Copy-Item -Path $BackendPath -Destination "$SetupDir\databiologics-api" -Recurse -Force
    Write-Success "Directories copied successfully!"
}

Write-Success "Project structure setup complete!"

# Create environment file
if (-not (Test-Path "$SetupDir\.env")) {
    Copy-Item "$SetupDir\env.example" "$SetupDir\.env"
    Write-Success "Environment file created from template!"
}
else {
    Write-Warning "Environment file already exists, skipping creation."
}

# Change to setup directory
Set-Location $SetupDir

# Stop any existing containers
Write-Status "Stopping any existing containers..."
docker-compose down 2>$null

# Build and start containers
Write-Status "Building containers (this may take a few minutes)..."
docker-compose build --no-cache
if ($LASTEXITCODE -ne 0) {
    Write-Error "Failed to build containers"
    exit 1
}

Write-Status "Starting containers..."
docker-compose up -d
if ($LASTEXITCODE -ne 0) {
    Write-Error "Failed to start containers"
    exit 1
}

Write-Success "Containers started successfully!"

# Show status
Write-Host ""
Write-Status "Container status:"
docker-compose ps

Write-Host ""
Write-Status "Application URLs:"
Write-Host "  Frontend: http://localhost:3000"
Write-Host "  Backend API: http://localhost:3001"
Write-Host "  Database: localhost:5432"

Write-Host ""
Write-Status "Useful commands:"
Write-Host "  View logs: docker-compose logs -f [service_name]"
Write-Host "  Stop all: docker-compose down"
Write-Host "  Restart: docker-compose restart [service_name]"
Write-Host "  Shell access: docker-compose exec [service_name] sh"

Write-Host ""
Write-Success "Setup complete! Your Databiologics application is now running in Docker."
