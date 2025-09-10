# Skillzy Hub AWS Infrastructure

Complete AWS infrastructure setup with staging and production environments using Terraform.

## Architecture Overview

```
Internet Gateway
       |
   Public Subnets (2 AZs)
       |
Application Load Balancer
       |
   Frontend EC2 (Auto Scaling)
       |
   Private Subnets (2 AZs)
       |
   Backend EC2 (Auto Scaling)
       |
   RDS PostgreSQL (Multi-AZ in Prod)
```

## Infrastructure Components

- **Networking**: VPC with public/private subnets across 2 AZs
- **Compute**: Auto Scaling Groups for frontend/backend with Launch Templates
- **Database**: RDS PostgreSQL with automated backups and read replica (prod)
- **Storage**: S3 buckets with lifecycle policies and encryption
- **CI/CD**: ECR repositories and GitHub Actions integration
- **Security**: Security Groups, IAM roles, and OIDC for GitHub Actions

## Prerequisites

1. **AWS CLI** configured with appropriate credentials
2. **Terraform** >= 1.0
3. **GitHub repository** for CI/CD integration
4. **AWS key pairs** created for EC2 instances

## Directory Structure

```
terraform/
├── environments/
│   ├── staging/          # Staging environment
│   └── prod/            # Production environment
├── modules/
│   ├── networking/      # VPC, subnets, gateways
│   ├── security/        # Security groups, IAM
│   ├── compute/         # EC2, ALB, Auto Scaling
│   ├── database/        # RDS PostgreSQL
│   ├── storage/         # S3 buckets
│   └── cicd/           # ECR, GitHub Actions IAM
└── .github/workflows/   # GitHub Actions workflows
```

## Quick Start

### 1. Configure Variables

Edit `terraform/environments/staging/terraform.tfvars`:

```hcl
github_repo_owner = "your-github-username"
db_password       = "your-secure-password"
```

### 2. Initialize and Apply Staging

```bash
cd terraform/environments/staging

# Initialize Terraform
terraform init

# Review the plan
terraform plan

# Apply the infrastructure
terraform apply
```

### 3. Configure Production

```bash
cd terraform/environments/prod

# Update terraform.tfvars with production values
# Initialize and apply
terraform init
terraform plan
terraform apply
```

## Environment Differences

| Component | Staging | Production |
|-----------|---------|------------|
| Instance Types | t3.micro | t3.small |
| RDS Instance | db.t3.micro | db.t3.small |
| Multi-AZ RDS | No | Yes |
| Read Replica | No | Yes |
| Auto Scaling Min/Max | 1/3 | 2/3 |
| ALB Deletion Protection | No | Yes |
| Enhanced Monitoring | No | Yes |

## Security Considerations

### Current Security Issues (Checkov Findings)

1. **ALB Security**: Missing `drop_invalid_header_fields` setting
2. **Security Groups**: Missing descriptions for egress rules
3. **S3 Logging**: Access logging not enabled for S3 buckets
4. **SSH Access**: Currently allows SSH from 0.0.0.0/0 (restrict in production)

### Recommended Security Improvements

```hcl
# Add to ALB configuration
resource "aws_lb" "main" {
  # ... existing configuration ...
  drop_invalid_header_fields = true
}

# Add descriptions to security group rules
egress {
  description = "All outbound traffic"
  from_port   = 0
  to_port     = 0
  protocol    = "-1"
  cidr_blocks = ["0.0.0.0/0"]
}

# Enable S3 access logging
resource "aws_s3_bucket_logging" "main" {
  bucket = aws_s3_bucket.main.bucket
  target_bucket = aws_s3_bucket.access_logs.bucket
  target_prefix = "access-logs/"
}
```

## GitHub Actions Setup

### 1. Configure Secrets

Add these secrets to your GitHub repository:

```
AWS_ROLE_ARN_STAGING: arn:aws:iam::ACCOUNT:role/skillzy-hub-staging-github-actions-role
AWS_ROLE_ARN_PROD:    arn:aws:iam::ACCOUNT:role/skillzy-hub-prod-github-actions-role
DB_PASSWORD_STAGING:  your-staging-db-password
DB_PASSWORD_PROD:     your-prod-db-password
```

### 2. Workflow Triggers

- **Staging**: Deploys on `develop` branch pushes
- **Production**: Deploys on `main` branch pushes and releases

## Database Connection

Retrieve database connection details:

```bash
# Get database endpoint
terraform output -raw database_endpoint

# Get connection string from SSM
aws ssm get-parameter --name "/skillzy-hub/staging/database_url" --with-decryption
```

## Monitoring and Logs

- **CloudWatch Logs**: Application logs in `/aws/ec2/skillzy-hub-{env}`
- **RDS Monitoring**: Enhanced monitoring enabled in production
- **ALB Access Logs**: Configure via ALB settings

## Cost Optimization

### Staging Environment
- t3.micro instances
- Single AZ RDS
- Shorter log retention (7 days)
- S3 object deletion after 365 days

### Production Environment  
- t3.small instances
- Multi-AZ RDS with read replica
- Longer log retention (30 days)
- S3 lifecycle transitions to IA/Glacier

## Cleanup

To destroy infrastructure:

```bash
# Staging
cd terraform/environments/staging
terraform destroy

# Production
cd terraform/environments/prod
terraform destroy
```

## Troubleshooting

### Common Issues

1. **Key Pair Not Found**: Create EC2 key pairs before applying
2. **S3 Backend Access**: Ensure proper IAM permissions for Terraform state
3. **GitHub Actions OIDC**: Verify OIDC provider and role trust relationships

### Health Checks

- **Frontend**: http://alb-dns-name/health
- **Backend**: Internal ALB health checks on port 5000
- **Database**: RDS monitoring via CloudWatch

## Next Steps

1. **Security Hardening**: Implement Checkov recommendations
2. **Monitoring**: Set up CloudWatch alarms and dashboards
3. **Backup Strategy**: Configure automated RDS and application backups
4. **SSL/TLS**: Add ACM certificates for HTTPS
5. **Domain Setup**: Configure Route 53 for custom domains
6. **WAF**: Add AWS WAF for additional security
7. **Container Orchestration**: Consider migrating to ECS/EKS