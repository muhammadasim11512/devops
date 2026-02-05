# Complete Deployment Checklist

## 🚀 Quick Deploy (One Command)
```bash
./deploy-complete.sh
```

## 📋 Manual Steps

### 1. Deploy Infrastructure
```bash
cd terraform
terraform init
terraform apply
```

### 2. Build & Push Images to ECR
```bash
# Login to ECR
aws ecr get-login-password --region us-east-1 | docker login --username AWS --password-stdin $(aws sts get-caller-identity --query Account --output text).dkr.ecr.us-east-1.amazonaws.com

# Build and push all images
docker build -t $(terraform output -raw ecr_redis_url):latest ./redis
docker push $(terraform output -raw ecr_redis_url):latest

docker build -t $(terraform output -raw ecr_backend_url):latest ./backend  
docker push $(terraform output -raw ecr_backend_url):latest

docker build -t $(terraform output -raw ecr_frontend_url):latest ./frontend
docker push $(terraform output -raw ecr_frontend_url):latest
```

### 3. Deploy to Kubernetes
```bash
# Copy kubeconfig
scp -i ~/.ssh/id_rsa ubuntu@$(terraform output -raw master_public_ip):/home/ubuntu/.kube/config ~/.kube/config

# Deploy application
kubectl apply -f k8s/
```

### 4. Setup GitHub Pipeline
```bash
# Add GitHub secrets (see docs/github-secrets.md)
# Push to trigger pipeline
git add .
git commit -m "Complete deployment"
git push origin main
```

## ✅ Verification

### Check Infrastructure
```bash
terraform output
kubectl get nodes
kubectl get all -n devops-app
```

### Test Application
```bash
# Get master IP
MASTER_IP=$(terraform output -raw master_public_ip)

# Test endpoints
curl http://$MASTER_IP/api/health
curl -X POST http://$MASTER_IP/api/login -H "Content-Type: application/json" -d '{"username":"admin","password":"password123"}'

# Access in browser
echo "Application: http://$MASTER_IP"
```

## 🎯 Final Status
- ✅ EC2 Kubernetes cluster (t2.micro)
- ✅ ECR repositories for all images
- ✅ Complete CI/CD pipeline
- ✅ Working login application
- ✅ All security best practices
- ✅ Auto-shutdown after 48 hours

**Total Cost: ~$1 for 2 days**