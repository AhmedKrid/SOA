#!/bin/bash

# PartySnap Backend Build Script

echo "================================"
echo "Building PartySnap Backend"
echo "================================"

# Navigate to backend directory
cd "$(dirname "$0")/../backend" || exit

# Clean previous builds
echo "Cleaning previous builds..."
mvn clean

# Run tests
echo "Running tests..."
mvn test

# Package application
echo "Packaging application..."
mvn package -DskipTests

# Check if build was successful
if [ -f "target/partysnap.war" ]; then
    echo "================================"
    echo "Build successful!"
    echo "WAR file: target/partysnap.war"
    echo "================================"
else
    echo "================================"
    echo "Build failed!"
    echo "================================"
    exit 1
fi
