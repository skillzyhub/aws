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

# Install Python and pip for a simple health check service
yum install -y python3 python3-pip
pip3 install flask

# Create a simple health check service
cat > /opt/${project_name}/health_check.py << 'EOF'
from flask import Flask, jsonify
import os

app = Flask(__name__)

@app.route('/health')
def health_check():
    return jsonify({
        'status': 'healthy',
        'service': 'backend',
        'environment': os.environ.get('ENVIRONMENT', '${environment}')
    }), 200

if __name__ == '__main__':
    app.run(host='0.0.0.0', port=5000, debug=False)
EOF

# Create systemd service for health check
cat > /etc/systemd/system/${project_name}-health.service << 'EOF'
[Unit]
Description=${project_name} Backend Health Check Service
After=network.target

[Service]
Type=simple
WorkingDirectory=/opt/${project_name}
ExecStart=/usr/bin/python3 health_check.py
Environment=ENVIRONMENT=${environment}
User=ec2-user
Restart=always

[Install]
WantedBy=multi-user.target
EOF

# Create systemd service for the main application
cat > /etc/systemd/system/${project_name}-backend.service << 'EOF'
[Unit]
Description=${project_name} Backend Service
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
systemctl enable ${project_name}-health.service
systemctl start ${project_name}-health.service
systemctl enable ${project_name}-backend.service