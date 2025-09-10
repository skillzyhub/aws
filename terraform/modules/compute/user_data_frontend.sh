#!/bin/bash
yum update -y
yum install -y docker git

# Start Docker service
systemctl start docker
systemctl enable docker
usermod -a -G docker ec2-user

# Install Docker Compose
curl -L "https://github.com/docker/compose/releases/latest/download/docker-compose-$(uname -s)-$(uname -m)" -o /usr/local/bin/docker-compose
chmod +x /usr/local/bin/docker-compose

# Install AWS CLI v2
curl "https://awscli.amazonaws.com/awscli-exe-linux-x86_64.zip" -o "awscliv2.zip"
unzip awscliv2.zip
./aws/install

# Configure ECR login
aws ecr get-login-password --region ${AWS_DEFAULT_REGION} | docker login --username AWS --password-stdin ${AWS_ACCOUNT_ID}.dkr.ecr.${AWS_DEFAULT_REGION}.amazonaws.com

# Create application directory
mkdir -p /opt/${project_name}
chown ec2-user:ec2-user /opt/${project_name}

# Create a simple health check endpoint
cat > /opt/${project_name}/health.html << 'EOF'
<!DOCTYPE html>
<html>
<head>
    <title>Health Check</title>
</head>
<body>
    <h1>Frontend Service - Healthy</h1>
    <p>Environment: ${environment}</p>
    <p>Service: Frontend</p>
</body>
</html>
EOF

# Install and start nginx for health checks
yum install -y nginx
cat > /etc/nginx/conf.d/health.conf << 'EOF'
server {
    listen 3000;
    location /health {
        root /opt/${project_name};
        try_files /health.html =200;
    }
}
EOF

systemctl start nginx
systemctl enable nginx

# Create systemd service for the application
cat > /etc/systemd/system/${project_name}-frontend.service << 'EOF'
[Unit]
Description=${project_name} Frontend Service
After=docker.service
Requires=docker.service

[Service]
Type=oneshot
RemainAfterExit=yes
WorkingDirectory=/opt/${project_name}
ExecStart=/usr/local/bin/docker-compose up -d
ExecStop=/usr/local/bin/docker-compose down
User=ec2-user

[Install]
WantedBy=multi-user.target
EOF

systemctl daemon-reload
systemctl enable ${project_name}-frontend.service