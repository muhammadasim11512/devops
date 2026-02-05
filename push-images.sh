#!/bin/bash

# Docker Hub Push Script
# Usage: ./push-images.sh <your-dockerhub-username>

if [ -z "$1" ]; then
    echo "Usage: $0 <dockerhub-username>"
    exit 1
fi

USERNAME=$1

echo "=== Building and Pushing Images to Docker Hub ==="

# Build and push redis
echo "Building redis image..."
docker build -t $USERNAME/redis:latest ./redis
docker push $USERNAME/redis:latest

# Build and push backend
echo "Building backend image..."
docker build -t $USERNAME/backend:latest ./backend
docker push $USERNAME/backend:latest

# Build and push frontend  
echo "Building frontend image..."
docker build -t $USERNAME/frontend:latest ./frontend
docker push $USERNAME/frontend:latest

echo "=== Images pushed successfully ==="
echo "Redis: $USERNAME/redis:latest"
echo "Backend: $USERNAME/backend:latest"
echo "Frontend: $USERNAME/frontend:latest"

# Update Kubernetes manifests
echo "Updating Kubernetes manifests..."
sed -i "s|your-registry/redis:latest|$USERNAME/redis:latest|g" k8s/redis.yaml
sed -i "s|your-registry/backend:latest|$USERNAME/backend:latest|g" k8s/backend.yaml
sed -i "s|your-registry/frontend:latest|$USERNAME/frontend:latest|g" k8s/frontend.yaml

echo "=== Kubernetes manifests updated ==="