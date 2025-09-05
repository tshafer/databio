# Databiologics Docker Setup

This setup provides a complete Docker environment for the Databiologics project with three containers:
- **Database**: PostgreSQL 15
- **Backend**: Node.js API server
- **Frontend**: React/Node.js UI application

## Prerequisites

- Docker Desktop installed and running
- Docker Compose (included with Docker Desktop)
- Your databiologics-UI and databiologics-api project directories

## Quick Start

### Initial Setup (First Time Only)
```bash
chmod +x setup.sh
./setup.sh /path/to/databiologics-UI /path/to/databiologics-api
```

### Daily Usage
```bash
# Start the application (auto-opens browser)
./start.sh

# Stop the application  
./stop.sh
```

**Note**: After the initial setup, you can use `./start.sh` and `./stop.sh` for daily development. Your project paths are automatically saved and reused.

See [QUICK_START.md](QUICK_START.md) for detailed usage instructions.

### For Windows (Command Prompt):
```cmd
setup.bat C:\path\to\databiologics-UI C:\path\to\databiologics-api
```

### For Windows (PowerShell):
```powershell
.\setup.ps1 -FrontendPath "C:\path\to\databiologics-UI" -BackendPath "C:\path\to\databiologics-api"
```

## What the Setup Does

1. **Validates Prerequisites**: Checks if Docker is installed and running
2. **Validates Paths**: Ensures your project directories exist
3. **Creates Project Structure**: Sets up symbolic links or copies to your projects
4. **Creates Environment File**: Copies `env.example` to `.env` for configuration
5. **Builds Containers**: Creates Docker images for frontend and backend
6. **Starts Services**: Launches all three containers with proper networking

## Container Details

### Database Container (`databiologics-db`)
- **Image**: PostgreSQL 15 Alpine
- **Port**: 5432
- **Database**: databiologics
- **User**: databiologics
- **Password**: databiologics123
- **Volume**: Persistent data storage

### Backend Container (`databiologics-backend`)
- **Base**: Node.js 18 Alpine
- **Port**: 3001
- **Environment**: Development mode with hot reload
- **Volume**: Your API project directory mounted for live updates

### Frontend Container (`databiologics-frontend`)
- **Base**: Node.js 18 Alpine
- **Port**: 3000
- **Environment**: Development mode with hot reload
- **Volume**: Your UI project directory mounted for live updates

## Accessing Your Application

After setup completes, you can access:
- **Frontend**: http://localhost:3000
- **Backend API**: http://localhost:21001
- **Database**: localhost:5432

## Useful Commands

### View Logs
```bash
# All services
docker-compose logs -f

# Specific service
docker-compose logs -f frontend
docker-compose logs -f backend
docker-compose logs -f db
```

### Container Management
```bash
# Stop all services
docker-compose down

# Restart a specific service
docker-compose restart frontend

# Rebuild and restart
docker-compose up --build

# Access container shell
docker-compose exec frontend sh
docker-compose exec backend sh
docker-compose exec db psql -U databiologics -d databiologics
```

### Database Management
```bash
# Connect to database
docker-compose exec db psql -U databiologics -d databiologics

# Backup database
docker-compose exec db pg_dump -U databiologics databiologics > backup.sql

# Restore database
docker-compose exec -T db psql -U databiologics -d databiologics < backup.sql
```

## Environment Configuration

The setup creates a `.env` file with default configuration. You can modify this file to change:
- Database credentials
- API URLs
- Port numbers
- Environment variables

## Troubleshooting

### Common Issues

1. **Port Already in Use**
   - Stop other services using ports 3000, 3001, or 5432
   - Or modify the ports in `docker-compose.yml`

2. **Permission Denied (Linux/macOS)**
   - Make sure the script is executable: `chmod +x setup.sh`

3. **Docker Not Running**
   - Start Docker Desktop
   - Wait for it to fully initialize

4. **Build Failures**
   - Check that your project directories contain valid `package.json` files
   - Ensure all dependencies are properly defined

5. **Container Won't Start**
   - Check logs: `docker-compose logs [service_name]`
   - Verify your project structure and dependencies

### Reset Everything
```bash
# Stop and remove all containers, networks, and volumes
docker-compose down -v --remove-orphans

# Remove all images
docker-compose down --rmi all

# Start fresh
./setup.sh /path/to/databiologics-UI /path/to/databiologics-api
```

## Development Workflow

1. **Code Changes**: Your local files are mounted into containers, so changes are reflected immediately
2. **Dependencies**: If you add new dependencies, rebuild the containers:
   ```bash
   docker-compose up --build
   ```
3. **Database Changes**: The database persists between restarts, but you can reset it by removing the volume

## File Structure

```
databiologics-docker-setup/
├── docker-compose.yml          # Main Docker Compose configuration
├── databiologics-UI/           # Symlink to your UI project
├── databiologics-api/          # Symlink to your API project
├── init-db/                    # Database initialization scripts
│   └── 01-init.sql
├── setup.sh                    # macOS/Linux setup script
├── setup.bat                   # Windows batch setup script
├── setup.ps1                   # Windows PowerShell setup script
├── env.example                 # Environment configuration template
└── README.md                   # This file
```

## Support

If you encounter issues:
1. Check the troubleshooting section above
2. Review Docker and Docker Compose logs
3. Ensure your project directories have the correct structure
4. Verify all prerequisites are met
