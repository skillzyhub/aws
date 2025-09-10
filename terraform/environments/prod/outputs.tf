output "vpc_id" {
  description = "ID of the VPC"
  value       = module.networking.vpc_id
}

output "alb_dns_name" {
  description = "DNS name of the Application Load Balancer"
  value       = module.compute.alb_dns_name
}

output "alb_zone_id" {
  description = "Zone ID of the Application Load Balancer"
  value       = module.compute.alb_zone_id
}

output "frontend_instance_ids" {
  description = "IDs of frontend EC2 instances"
  value       = module.compute.frontend_instance_ids
}

output "backend_instance_ids" {
  description = "IDs of backend EC2 instances"
  value       = module.compute.backend_instance_ids
}

output "database_endpoint" {
  description = "RDS instance endpoint"
  value       = module.database.database_endpoint
  sensitive   = true
}

output "s3_bucket_name" {
  description = "Name of the S3 bucket"
  value       = module.storage.s3_bucket_name
}

output "ecr_frontend_repository_url" {
  description = "URL of the frontend ECR repository"
  value       = module.cicd.ecr_frontend_repository_url
}

output "ecr_backend_repository_url" {
  description = "URL of the backend ECR repository"
  value       = module.cicd.ecr_backend_repository_url
}

output "github_actions_role_arn" {
  description = "ARN of the GitHub Actions IAM role"
  value       = module.cicd.github_actions_role_arn
}