terraform {
  required_version = ">= 1.0"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }

# backend "s3" {
  #   bucket = "skillzy-hub-terraform-state-staging"
  #   key    = "staging/terraform.tfstate"
  #   region = "us-east-1"
  # }
  
  # Using local backend for validation
  backend "local" {
    path = "terraform.tfstate"
  }
}

provider "aws" {
  region = var.aws_region
  
  default_tags {
    tags = {
      Environment = var.environment
      Project     = var.project_name
      ManagedBy   = "terraform"
    }
  }
}

# Data sources
data "aws_availability_zones" "available" {
  state = "available"
}

# Networking module
module "networking" {
  source = "../../modules/networking"
  
  project_name          = var.project_name
  environment          = var.environment
  vpc_cidr             = var.vpc_cidr
  availability_zones   = data.aws_availability_zones.available.names
  public_subnet_cidrs  = var.public_subnet_cidrs
  private_subnet_cidrs = var.private_subnet_cidrs
}

# Security module
module "security" {
  source = "../../modules/security"
  
  project_name    = var.project_name
  environment     = var.environment
  vpc_id          = module.networking.vpc_id
  management_cidr = var.management_cidr
}

# Database module
module "database" {
  source = "../../modules/database"
  
  project_name           = var.project_name
  environment           = var.environment
  vpc_id                = module.networking.vpc_id
  private_subnet_ids    = module.networking.private_subnet_ids
  database_security_group_id = module.security.database_security_group_id
  
  db_instance_class = var.db_instance_class
  db_name          = var.db_name
  db_username      = var.db_username
  db_password      = var.db_password
}

# Storage module
module "storage" {
  source = "../../modules/storage"
  
  project_name = var.project_name
  environment  = var.environment
}

# Compute module
module "compute" {
  source = "../../modules/compute"
  
  project_name                = var.project_name
  environment                = var.environment
  vpc_id                     = module.networking.vpc_id
  public_subnet_ids          = module.networking.public_subnet_ids
  private_subnet_ids         = module.networking.private_subnet_ids
  frontend_security_group_id = module.security.frontend_security_group_id
  backend_security_group_id  = module.security.backend_security_group_id
  alb_security_group_id      = module.security.alb_security_group_id
  ec2_instance_profile_name  = module.security.ec2_instance_profile_name
  
  frontend_instance_type = var.frontend_instance_type
  backend_instance_type  = var.backend_instance_type
  key_pair_name         = var.key_pair_name
}

# CI/CD module
module "cicd" {
  source = "../../modules/cicd"
  
  project_name = var.project_name
  environment  = var.environment
  
  github_repo_owner = var.github_repo_owner
  github_repo_name  = var.github_repo_name
}