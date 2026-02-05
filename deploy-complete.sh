#!/bin/bash

echo "=== Complete AWS Deployment with ECR ==="

# Check prerequisites
if ! command -v terraform &> /dev/null; then
    echo "❌ Terraform not installed"
    exit 1
fi

if ! command -v aws &> /dev/null; then
    echo "❌ AWS CLI not installed"
    exit 1
fi

# Check SSH key
if [ ! -f ~/.ssh/id_rsa.pub ]; then
    echo "❌ SSH key not found. Generate with: ssh-keygen -t rsa"
    exit 1
fi

echo "✅ Prerequisites check passed"

# Deploy infrastructure
echo "🚀 Deploying AWS infrastructure with ECR..."
cd terraform
terraform init
terraform plan
terraform apply -auto-approve

# Get outputs
MASTER_IP=$(terraform output -raw master_public_ip)
ECR_FRONTEND=$(terraform output -raw ecr_frontend_url)
ECR_BACKEND=$(terraform output -raw ecr_backend_url)
ECR_REDIS=$(terraform output -raw ecr_redis_url)
AWS_ACCOUNT_ID=$(aws sts get-caller-identity --query Account --output text)

echo "✅ Infrastructure deployed"
echo "✅ Master IP: $MASTER_IP"
echo "✅ ECR repositories created"

# Wait for instances to be ready
echo "⏳ Waiting for instances to initialize (5 minutes)..."
sleep 300

# Build and push images to ECR
echo "🐳 Building and pushing Docker images to ECR..."
aws ecr get-login-password --region us-east-1 | docker login --username AWS --password-stdin $AWS_ACCOUNT_ID.dkr.ecr.us-east-1.amazonaws.com

# Build and push Redis
docker build -t $ECR_REDIS:latest ./redis
docker push $ECR_REDIS:latest

# Build and push Backend
docker build -t $ECR_BACKEND:latest ./backend
docker push $ECR_BACKEND:latest

# Build and push Frontend
docker build -t $ECR_FRONTEND:latest ./frontend
docker push $ECR_FRONTEND:latest

echo "✅ All images pushed to ECR"

# Update Kubernetes manifests with ECR URLs
sed -i "s|your-registry/redis:latest|$ECR_REDIS:latest|g" ../k8s/redis.yaml
sed -i "s|your-registry/backend:latest|$ECR_BACKEND:latest|g" ../k8s/backend.yaml
sed -i "s|your-registry/frontend:latest|$ECR_FRONTEND:latest|g" ../k8s/frontend.yaml

# Copy kubeconfig and deploy
echo "📋 Copying kubeconfig..."
scp -i ~/.ssh/id_rsa -o StrictHostKeyChecking=no ubuntu@$MASTER_IP:/home/ubuntu/.kube/config ~/.kube/config
sed -i "s/server: https:\/\/.*:6443/server: https:\/\/$MASTER_IP:6443/g" ~/.kube/config

# Test connection
echo "🧪 Testing Kubernetes connection..."
kubectl get nodes

# Deploy application
echo "🚀 Deploying application to Kubernetes..."
cd ..
kubectl apply -f k8s/

# Wait for deployments
echo "⏳ Waiting for deployments..."
kubectl wait --for=condition=available --timeout=300s deployment/backend -n devops-app
kubectl wait --for=condition=available --timeout=300s deployment/frontend -n devops-app

echo "✅ Deployment complete!"
echo "🌐 Application URL: http://$MASTER_IP"
echo "🔑 Login: admin / password123"
echo "📊 Check status: kubectl get all -n devops-app"