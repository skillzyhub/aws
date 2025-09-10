# Environment configuration
aws_region   = "us-east-1"
environment  = "staging"
project_name = "skillzy-hub"

# Networking configuration
vpc_cidr             = "10.1.0.0/16"
public_subnet_cidrs  = ["10.1.1.0/24", "10.1.2.0/24"]
private_subnet_cidrs = ["10.1.10.0/24", "10.1.20.0/24"]

# Compute configuration
frontend_instance_type = "t3.micro"
backend_instance_type  = "t3.micro"
key_pair_name         = "skillzy-hub-staging"

# Database configuration
db_instance_class = "db.t3.micro"
db_name          = "skillzyhub"
db_username      = "skillzyadmin"
# db_password is set via environment variable or terraform.tfvars.local

# CI/CD configuration
github_repo_owner = "tyb9900"
github_repo_name  = "skillzy_hub"

# Management access (update with your IP address)
management_cidr = "10.0.0.0/16"  # Change this to YOUR_IP/32 for production