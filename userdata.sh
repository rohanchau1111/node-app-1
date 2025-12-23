#!/bin/bash
set -e

# Update system
yum update -y

# Install Docker
amazon-linux-extras install docker -y
systemctl start docker
systemctl enable docker

# Add ec2-user to docker group
usermod -aG docker ec2-user

# Install Git
yum install -y git

# Install AWS CLI v2
curl "https://awscli.amazonaws.com/awscli-exe-linux-x86_64.zip" -o "awscliv2.zip"
yum install -y unzip
unzip awscliv2.zip
./aws/install

# Switch to ec2-user and run app setup
su - ec2-user << 'EOF'

# ECR login
aws ecr get-login-password --region us-east-1 \
 | docker login --username AWS --password-stdin 559050222553.dkr.ecr.us-east-1.amazonaws.com

# Clone repo
cd /home/ec2-user
git clone https://github.com/rohanchau1111/node-app.git app
cd app

# Build Docker image
docker build -t node-app .

# Tag and push to ECR
docker tag node-app:latest 559050222553.dkr.ecr.us-east-1.amazonaws.com/node-app:latest
docker push 559050222553.dkr.ecr.us-east-1.amazonaws.com/node-app:latest

EOF
