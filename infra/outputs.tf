output "aws_region" {
  description = "AWS region used by this deployment."
  value       = var.aws_region
}

output "ecr_repository_url" {
  description = "ECR repository URL to configure in GitHub Actions."
  value       = aws_ecr_repository.app.repository_url
}

output "instance_id" {
  description = "EC2 instance ID to configure in GitHub Actions."
  value       = aws_instance.app.id
}

output "instance_public_ip" {
  description = "Public IPv4 address for the demo HTTP endpoint."
  value       = aws_instance.app.public_ip
}
