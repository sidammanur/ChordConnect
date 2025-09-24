#!/bin/bash

# ChordConnect Backend Deployment Script

echo "🚀 Deploying ChordConnect Backend..."

# Check if Docker is installed
if ! command -v docker &> /dev/null; then
    echo "❌ Docker is not installed. Please install Docker first."
    exit 1
fi

# Stop and remove existing container if running
echo "🛑 Stopping existing container..."
docker stop chordconnect-backend 2>/dev/null || true
docker rm chordconnect-backend 2>/dev/null || true

# Build Docker image
echo "📦 Building Docker image..."
docker build -t chordconnect-backend .

if [ $? -ne 0 ]; then
    echo "❌ Docker build failed!"
    exit 1
fi

# Run the container
echo "🏃 Running ChordConnect Backend..."
docker run -d \
    --name chordconnect-backend \
    -p 8000:8000 \
    -e PORT=8000 \
    chordconnect-backend

if [ $? -eq 0 ]; then
    echo "✅ ChordConnect Backend is running on http://localhost:8000"
    echo "📖 API Documentation: http://localhost:8000/docs"
    echo "🔍 Health Check: http://localhost:8000/health"
    echo ""
    echo "📋 Container logs:"
    docker logs chordconnect-backend
else
    echo "❌ Failed to start container!"
    exit 1
fi 