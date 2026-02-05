#!/bin/bash

echo "=== 2-Day AWS Deployment (Auto-Shutdown) ==="

# Deploy with auto-shutdown
cd terraform
terraform init
terraform apply -var="auto_shutdown_hours=48" -auto-approve

MASTER_IP=$(terraform output -raw master_public_ip)
echo "✅ Instances will auto-shutdown in 48 hours"
echo "✅ Master IP: $MASTER_IP"
echo "💰 Estimated cost for 2 days: ~$1"

# Wait and deploy
sleep 300
scp -i ~/.ssh/id_rsa -o StrictHostKeyChecking=no ubuntu@$MASTER_IP:/home/ubuntu/.kube/config ~/.kube/config
sed -i "s/server: https:\/\/.*:6443/server: https:\/\/$MASTER_IP:6443/g" ~/.kube/config

kubectl get nodes
cd .. && kubectl apply -f k8s/

echo "🌐 Application: http://$MASTER_IP"
echo "⏰ Auto-shutdown: 48 hours"