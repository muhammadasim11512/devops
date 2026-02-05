# AWS Deployment Guide

## Prerequisites
```bash
# Install Terraform
curl -fsSL https://apt.releases.hashicorp.com/gpg | sudo apt-key add -
sudo apt-add-repository "deb [arch=amd64] https://apt.releases.hashicorp.com $(lsb_release -cs) main"
sudo apt-get update && sudo apt-get install terraform

# Install AWS CLI
curl "https://awscli.amazonaws.com/awscli-exe-linux-x86_64.zip" -o "awscliv2.zip"
unzip awscliv2.zip && sudo ./aws/install

# Configure AWS credentials
aws configure
```

## Generate SSH Key
```bash
ssh-keygen -t rsa -b 4096 -f ~/.ssh/id_rsa
```

## Deploy Infrastructure
```bash
# One-command deployment
./deploy-aws.sh

# Or manual steps:
cd terraform
terraform init
terraform apply
```

## Infrastructure Created
- ✅ VPC with public subnet
- ✅ 2 EC2 instances (t2.micro)
  - Master: 1 CPU, 1GB RAM
  - Worker: 1 CPU, 1GB RAM
- ✅ Elastic IP for master node
- ✅ Security groups with required ports
- ✅ Auto-installation of Docker + Kubernetes

## Access Application
```bash
# Get master IP
terraform output master_public_ip

# Access application
http://<master-ip>
```

## Manual Worker Join (if needed)
```bash
# SSH to master
ssh -i ~/.ssh/id_rsa ubuntu@<master-ip>

# Get join command
cat /home/ubuntu/join-command.sh

# SSH to worker and run join command
ssh -i ~/.ssh/id_rsa ubuntu@<worker-ip>
sudo <join-command>
```

## Cleanup
```bash
cd terraform
terraform destroy -auto-approve
```

## Cost Estimate (2 Days Only)
- 2 x t2.micro: **FREE** (Free Tier)
- 1 x Elastic IP: ~$0.24/2 days
- **Total: ~$1 for 2 days** (or FREE if new AWS account)

## Auto-Shutdown
Instances automatically shutdown after 48 hours to prevent charges.

## Quick 2-Day Deployment
```bash
./deploy-2days.sh
```