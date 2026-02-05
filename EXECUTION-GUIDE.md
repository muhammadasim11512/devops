# DevOps Assignment - Step by Step Execution Guide

## Overview
This project implements a simple 3-tier application with login functionality:
- **Frontend**: React app with login form
- **Backend**: Node.js API with authentication and Redis integration  
- **Redis**: Session storage

## Quick Local Test (Before Kubernetes)
```bash
# Terminal 1 - Start Redis
docker run --name redis -p 6379:6379 -d redis:alpine

# Terminal 2 - Start Backend
cd backend
npm install
npm start

# Terminal 3 - Start Frontend  
cd frontend
npm install
npm start

# Test the application at http://localhost:3000
# Login: admin / password123
```

## Phase-by-Phase Execution

### Phase 1: VM Setup ✅
1. Create 2 VMs (Master: 2CPU/4GB, Worker: 2CPU/4GB)
2. Install Docker, kubeadm, kubelet, kubectl on both
3. Initialize cluster on master: `kubeadm init`
4. Join worker node to cluster
5. Install CNI (Flannel)
6. Verify: `kubectl get nodes`

### Phase 2: Containerization ✅
```bash
# Build images
docker build -t your-registry/backend:latest ./backend
docker build -t your-registry/frontend:latest ./frontend

# Test locally
docker-compose up  # (create docker-compose.yml if needed)
```

### Phase 3: Kubernetes Deployment ✅
```bash
# Deploy in order
kubectl apply -f k8s/namespace.yaml
kubectl apply -f k8s/configmap.yaml  
kubectl apply -f k8s/secret.yaml
kubectl apply -f k8s/redis.yaml
kubectl apply -f k8s/backend.yaml
kubectl apply -f k8s/frontend.yaml

# Verify
kubectl get pods -n devops-app
```

### Phase 4: Ingress Setup ✅
```bash
# Install NGINX Ingress Controller
kubectl apply -f https://raw.githubusercontent.com/kubernetes/ingress-nginx/controller-v1.8.1/deploy/static/provider/baremetal/deploy.yaml

# Apply ingress
kubectl apply -f k8s/ingress.yaml

# Get access IP
kubectl get svc -n ingress-nginx
```

### Phase 5: CI/CD Pipeline ✅
1. Push code to GitHub
2. Add Docker Hub credentials to GitHub secrets
3. Update image names in workflow file
4. Pipeline will auto-trigger on push to main

### Phase 6: Security Implementation ✅
- ✅ Non-root containers (USER 1001)
- ✅ securityContext in all deployments
- ✅ Resource limits defined
- ✅ Secrets for sensitive data
- ✅ ReadOnlyRootFilesystem
- ✅ Drop ALL capabilities

## Testing Checklist
- [ ] VMs created and cluster initialized
- [ ] All pods running: `kubectl get pods -n devops-app`
- [ ] Services accessible: `kubectl get svc -n devops-app`
- [ ] Ingress working: `curl http://ingress-ip/api/health`
- [ ] Frontend loads in browser
- [ ] Login works with admin/password123
- [ ] CI/CD pipeline passes
- [ ] Security scans pass

## Troubleshooting
```bash
# Check pod logs
kubectl logs -f deployment/backend -n devops-app
kubectl logs -f deployment/frontend -n devops-app

# Check ingress
kubectl describe ingress app-ingress -n devops-app

# Port forward for testing
kubectl port-forward svc/backend 5000:5000 -n devops-app
kubectl port-forward svc/frontend 3000:3000 -n devops-app
```

## Demo Points
1. Show cluster: `kubectl get nodes`
2. Show deployments: `kubectl get all -n devops-app`
3. Access application in browser
4. Demonstrate login functionality
5. Show CI/CD pipeline in GitHub Actions
6. Show security configurations in manifests