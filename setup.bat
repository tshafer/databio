@echo off
REM Databiologics Docker Setup Script for Windows
REM This script sets up the Docker environment for the Databiologics project

setlocal enabledelayedexpansion

REM Check if two arguments are provided
if "%~2"=="" (
    echo [ERROR] Usage: setup.bat ^<frontend_path^> ^<backend_path^>
    echo Example: setup.bat C:\Users\username\Projects\databiologics-UI C:\Users\username\Projects\databiologics-api
    exit /b 1
)

set FRONTEND_PATH=%~1
set BACKEND_PATH=%~2

echo [INFO] Databiologics Docker Setup
echo [INFO] Frontend path: %FRONTEND_PATH%
echo [INFO] Backend path: %BACKEND_PATH%
echo [INFO] OS: Windows
echo.

REM Check if Docker is installed
docker --version >nul 2>&1
if errorlevel 1 (
    echo [ERROR] Docker is not installed. Please install Docker Desktop first.
    echo Download from: https://www.docker.com/products/docker-desktop
    exit /b 1
)

REM Check if Docker is running
docker info >nul 2>&1
if errorlevel 1 (
    echo [ERROR] Docker is not running. Please start Docker Desktop.
    exit /b 1
)

echo [SUCCESS] Docker is installed and running!

REM Validate paths
if not exist "%FRONTEND_PATH%" (
    echo [ERROR] Frontend path does not exist: %FRONTEND_PATH%
    exit /b 1
)

if not exist "%BACKEND_PATH%" (
    echo [ERROR] Backend path does not exist: %BACKEND_PATH%
    exit /b 1
)

echo [SUCCESS] Project paths are valid!

REM Get the directory where this script is located
set SETUP_DIR=%~dp0

REM Create symlinks (Windows requires admin privileges for symlinks)
echo [INFO] Setting up project structure...
if exist "%SETUP_DIR%databiologics-UI" rmdir /s /q "%SETUP_DIR%databiologics-UI"
if exist "%SETUP_DIR%databiologics-api" rmdir /s /q "%SETUP_DIR%databiologics-api"

REM Use mklink to create symbolic links
mklink /D "%SETUP_DIR%databiologics-UI" "%FRONTEND_PATH%" >nul 2>&1
if errorlevel 1 (
    echo [WARNING] Could not create symlink for frontend. Copying instead...
    xcopy "%FRONTEND_PATH%" "%SETUP_DIR%databiologics-UI\" /E /I /H /Y >nul
)

mklink /D "%SETUP_DIR%databiologics-api" "%BACKEND_PATH%" >nul 2>&1
if errorlevel 1 (
    echo [WARNING] Could not create symlink for backend. Copying instead...
    xcopy "%BACKEND_PATH%" "%SETUP_DIR%databiologics-api\" /E /I /H /Y >nul
)

echo [SUCCESS] Project structure setup complete!

REM Create environment file
if not exist "%SETUP_DIR%.env" (
    copy "%SETUP_DIR%env.example" "%SETUP_DIR%.env" >nul
    echo [SUCCESS] Environment file created from template!
) else (
    echo [WARNING] Environment file already exists, skipping creation.
)

REM Change to setup directory
cd /d "%SETUP_DIR%"

REM Stop any existing containers
echo [INFO] Stopping any existing containers...
docker-compose down >nul 2>&1

REM Build and start containers
echo [INFO] Building containers (this may take a few minutes)...
docker-compose build --no-cache
if errorlevel 1 (
    echo [ERROR] Failed to build containers
    exit /b 1
)

echo [INFO] Starting containers...
docker-compose up -d
if errorlevel 1 (
    echo [ERROR] Failed to start containers
    exit /b 1
)

echo [SUCCESS] Containers started successfully!

REM Show status
echo.
echo [INFO] Container status:
docker-compose ps

echo.
echo [INFO] Application URLs:
echo   Frontend: http://localhost:3000
echo   Backend API: http://localhost:3001
echo   Database: localhost:5432

echo.
echo [INFO] Useful commands:
echo   View logs: docker-compose logs -f [service_name]
echo   Stop all: docker-compose down
echo   Restart: docker-compose restart [service_name]
echo   Shell access: docker-compose exec [service_name] sh

echo.
echo [SUCCESS] Setup complete! Your Databiologics application is now running in Docker.

pause
