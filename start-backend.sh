#!/bin/sh
cd /app/applications/data_biologics
if [ -f .database_setup_complete ]; then
  echo "Starting Rails application..."
  # Use the root bundle to avoid Ruby version conflicts
  cd /app && bundle exec foreman start -f /app/applications/data_biologics/Procfile -p 21001
else
  echo "Database setup required. Run the setup script first."
  echo "Container will wait for database setup..."
  sleep infinity
fi
