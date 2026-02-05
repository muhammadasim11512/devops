output "master_public_ip" {
  description = "Public IP of master node"
  value       = aws_eip.k8s_eip.public_ip
}

output "master_private_ip" {
  description = "Private IP of master node"
  value       = aws_instance.k8s_master.private_ip
}

output "worker_private_ip" {
  description = "Private IP of worker node"
  value       = aws_instance.k8s_worker.private_ip
}

output "ssh_command_master" {
  description = "SSH command for master node"
  value       = "ssh -i ~/.ssh/id_rsa ubuntu@${aws_eip.k8s_eip.public_ip}"
}

output "application_url" {
  description = "Application URL"
  value       = "http://${aws_eip.k8s_eip.public_ip}"
}

output "ecr_frontend_url" {
  description = "ECR Frontend repository URL"
  value       = aws_ecr_repository.frontend.repository_url
}

output "ecr_backend_url" {
  description = "ECR Backend repository URL"
  value       = aws_ecr_repository.backend.repository_url
}

output "ecr_redis_url" {
  description = "ECR Redis repository URL"
  value       = aws_ecr_repository.redis.repository_url
}