#!/bin/bash

echo "=== AWS Kubernetes Deployment Script ==="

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
echo "🚀 Deploying AWS infrastructure..."
cd terraform
terraform init
terraform plan
terraform apply -auto-approve

# Get outputs
MASTER_IP=$(terraform output -raw master_public_ip)
echo "✅ Master node IP: $MASTER_IP"

# Wait for instances to be ready
echo "⏳ Waiting for instances to initialize (5 minutes)..."
sleep 300

# Copy kubeconfig
echo "📋 Copying kubeconfig..."
scp -i ~/.ssh/id_rsa -o StrictHostKeyChecking=no ubuntu@$MASTER_IP:/home/ubuntu/.kube/config ~/.kube/config

# Update kubeconfig server IP
sed -i "s/server: https:\/\/.*:6443/server: https:\/\/$MASTER_IP:6443/g" ~/.kube/config

# Test connection
echo "🧪 Testing Kubernetes connection..."
kubectl get nodes

# Deploy application
echo "🚀 Deploying application..."
cd ..
kubectl apply -f k8s/

echo "✅ Deployment complete!"
echo "🌐 Application URL: http://$MASTER_IP"
echo "🔑 Login: admin / password123"