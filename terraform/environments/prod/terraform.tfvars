# Environment configuration
aws_region   = "us-east-1"
environment  = "prod"
project_name = "skillzy-hub"

# Networking configuration
vpc_cidr             = "10.0.0.0/16"
public_subnet_cidrs  = ["10.0.1.0/24", "10.0.2.0/24"]
private_subnet_cidrs = ["10.0.10.0/24", "10.0.20.0/24"]

# Compute configuration
frontend_instance_type = "t3.small"
backend_instance_type  = "t3.small"
key_pair_name         = "skillzy-hub-prod"

# Database configuration
db_instance_class = "db.t3.small"
db_name          = "skillzyhub"
db_username      = "skillzyadmin"
# db_password is set via environment variable or terraform.tfvars.local

# CI/CD configuration
github_repo_owner = "tyb9900"  # Update this
github_repo_name  = "skillzy_hub"