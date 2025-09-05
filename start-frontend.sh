#!/bin/sh

# Build the core package first since other packages depend on it
echo "Building core package..."
yarn workspace @perk-ui/core build

# Start the main development server (dbio-impact app)
echo "Starting dbio-impact application..."
yarn dbio-impact start
