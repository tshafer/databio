# Databiologics Quick Start Guide

## Initial Setup (First Time Only)

Run the setup script with your project paths:

```bash
./setup.sh /path/to/databiologics-UI /path/to/databiologics-api
```

This will:
- Create symlinks to your projects
- Build Docker containers
- Set up the database (with first-install detection)
- Save your paths to a config file for future use

## Daily Usage

### Start the Application
```bash
./start.sh
```
*Note: This will automatically open the frontend in your browser*

### Stop the Application
```bash
./stop.sh
```

### View Logs
```bash
docker-compose logs -f [service_name]
```

### Access Container Shells
```bash
# Backend container
docker-compose exec backend sh

# Frontend container  
docker-compose exec frontend sh

# Database container
docker-compose exec db sh
```

## Application URLs

- **Frontend**: http://localhost:3000
- **Backend API**: http://localhost:21003
- **Database**: localhost:5432

## Configuration

Your project paths are stored in `.databio-config` and will be used automatically by the start script.

## Troubleshooting

If you need to change project paths, simply run the setup script again with new paths:

```bash
./setup.sh /new/path/to/frontend /new/path/to/backend
```

The setup script will update the configuration and rebuild containers as needed.
