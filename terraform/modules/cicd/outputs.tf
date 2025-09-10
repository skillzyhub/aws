output "ecr_frontend_repository_url" {
  description = "URL of the frontend ECR repository"
  value       = aws_ecr_repository.frontend.repository_url
}

output "ecr_backend_repository_url" {
  description = "URL of the backend ECR repository"
  value       = aws_ecr_repository.backend.repository_url
}

output "ecr_frontend_repository_arn" {
  description = "ARN of the frontend ECR repository"
  value       = aws_ecr_repository.frontend.arn
}

output "ecr_backend_repository_arn" {
  description = "ARN of the backend ECR repository"
  value       = aws_ecr_repository.backend.arn
}

output "github_actions_role_arn" {
  description = "ARN of the GitHub Actions IAM role"
  value       = aws_iam_role.github_actions.arn
}

output "github_oidc_provider_arn" {
  description = "ARN of the GitHub OIDC provider"
  value       = aws_iam_openid_connect_provider.github_actions.arn
}

output "database_url_parameter_name" {
  description = "Name of the database URL parameter in Systems Manager"
  value       = aws_ssm_parameter.database_url.name
}

output "frontend_ecr_parameter_name" {
  description = "Name of the frontend ECR URL parameter in Systems Manager"
  value       = aws_ssm_parameter.frontend_ecr_url.name
}

output "backend_ecr_parameter_name" {
  description = "Name of the backend ECR URL parameter in Systems Manager"
  value       = aws_ssm_parameter.backend_ecr_url.name
}