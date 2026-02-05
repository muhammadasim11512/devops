# Deployment Guide

## Phase 2: Build Images
```bash
# Build backend
cd backend
docker build -t your-registry/backend:latest .

# Build frontend  
cd ../frontend
docker build -t your-registry/frontend:latest .

# Push to registry
docker push your-registry/backend:latest
docker push your-registry/frontend:latest
```

## Phase 3: Deploy to Kubernetes
```bash
# Apply all manifests
kubectl apply -f k8s/namespace.yaml
kubectl apply -f k8s/configmap.yaml
kubectl apply -f k8s/secret.yaml
kubectl apply -f k8s/redis.yaml
kubectl apply -f k8s/backend.yaml
kubectl apply -f k8s/frontend.yaml
```

## Phase 4: Install Ingress Controller
```bash
# Install NGINX Ingress Controller
kubectl apply -f https://raw.githubusercontent.com/kubernetes/ingress-nginx/controller-v1.8.1/deploy/static/provider/baremetal/deploy.yaml

# Apply ingress
kubectl apply -f k8s/ingress.yaml

# Get ingress IP
kubectl get svc -n ingress-nginx
```

## Verification
```bash
# Check pods
kubectl get pods -n devops-app

# Check services
kubectl get svc -n devops-app

# Test endpoints
curl http://<ingress-ip>/api/health
```

## Access Application
- Frontend: http://ingress-ip/
- Backend API: http://ingress-ip/api/health
- Login: admin / password123