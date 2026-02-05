# GitHub Secrets Setup for ECR Pipeline

## Required GitHub Secrets

Add these secrets in your GitHub repository:
**Settings → Secrets and variables → Actions → New repository secret**

### 1. AWS Credentials
```
AWS_ACCESS_KEY_ID: Your AWS access key
AWS_SECRET_ACCESS_KEY: Your AWS secret key
AWS_ACCOUNT_ID: Your 12-digit AWS account ID
```

### 2. Get AWS Account ID
```bash
aws sts get-caller-identity --query Account --output text
```

### 3. Create IAM User for GitHub Actions
```bash
# Create IAM user
aws iam create-user --user-name github-actions-user

# Attach policies
aws iam attach-user-policy --user-name github-actions-user --policy-arn arn:aws:iam::aws:policy/AmazonEC2ContainerRegistryFullAccess
aws iam attach-user-policy --user-name github-actions-user --policy-arn arn:aws:iam::aws:policy/AmazonEKSClusterPolicy

# Create access keys
aws iam create-access-key --user-name github-actions-user
```

## Pipeline Features
- ✅ Build and test Node.js applications
- ✅ Trivy security scanning
- ✅ Build Docker images
- ✅ Push to Amazon ECR
- ✅ Deploy to Kubernetes on EC2
- ✅ Auto-rollout status check

## Trigger Pipeline
```bash
git add .
git commit -m "Deploy to ECR and EC2"
git push origin main
```