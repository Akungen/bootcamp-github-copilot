# CloudSprint Deployment Guide

## Pre-Deployment Checklist

### AWS Account Setup
- [ ] AWS account created and verified
- [ ] IAM users created for team members
- [ ] AWS credentials configured (`aws configure`)
- [ ] S3 bucket created for Terraform state
- [ ] S3 versioning enabled
- [ ] CloudTrail enabled for audit trail

### Software Prerequisites
- [ ] Terraform >= 1.0 installed: `terraform --version`
- [ ] AWS CLI >= 2.0 installed: `aws --version`
- [ ] Docker CE installed: `docker --version`
- [ ] Ansible >= 2.10 installed: `ansible --version`
- [ ] Git installed: `git --version`
- [ ] SSH keys generated: `ssh-keygen -t rsa -b 4096`

### Repository Setup
- [ ] GitHub account created
- [ ] GitHub repository created (wordpress code)
- [ ] Team members have repository access
- [ ] SSH keys uploaded to GitHub account

### AWS Credentials
```bash
# Configure AWS credentials
aws configure

# Test credentials
aws sts get-caller-identity

# Verify S3 access
aws s3 ls s3://cloudsprint-terraform-state
```

## Step-by-Step Deployment

### Phase 1: Infrastructure (Day 1)

#### 1.1: Initialize Terraform

```bash
cd terraform

# Initialize Terraform (downloads providers)
terraform init

# Select workspace (optional)
terraform workspace new production
terraform workspace select production
```

#### 1.2: Validate and Plan

```bash
# Validate syntax
terraform validate

# Plan deployment (shows what will be created)
terraform plan -out=tfplan

# Review plan output carefully!
# Check:
# - VPC CIDR and subnets correct
# - Instance type and count
# - RDS configuration
# - Security groups

# Save plan for reproducibility
terraform show tfplan > plan.txt
```

#### 1.3: Apply Infrastructure

```bash
# Apply the planned configuration
terraform apply tfplan

# Wait for completion (5-10 minutes)
# Terraform will output:
# - VPC ID
# - Subnet IDs
# - Security Group IDs
# - RDS endpoint
# - ALB DNS name
# - Target Group ARN

# Save outputs
terraform output -json > infrastructure.json
```

#### 1.4: Verify Infrastructure

```bash
# Check AWS Console
# - VPC → Verify VPC created
# - Subnets → Verify 3 public, 3 private
# - Security Groups → Verify 3 groups
# - RDS → Verify database creating (takes 10-15 min)
# - ALB → Verify load balancer created

# Test RDS (once ready)
aws rds describe-db-instances --db-instance-identifier cloudsprint-wordpress-db

# Get RDS endpoint
terraform output rds_address
```

### Phase 2: Container Image (Day 2)

#### 2.1: Build Docker Image

```bash
cd docker

# Build the image
docker build -t cloudsprint-wordpress:latest .

# Tag with build number (optional)
docker tag cloudsprint-wordpress:latest cloudsprint-wordpress:v1.0

# List images
docker images | grep cloudsprint
```

#### 2.2: Test Docker Image Locally

```bash
# Start Docker Compose environment
docker-compose up -d

# Wait for services to start
sleep 10

# Test WordPress
curl http://localhost

# Check container logs
docker-compose logs wordpress

# Access WordPress
# Browser: http://localhost
# phpMyAdmin: http://localhost:8080

# Stop containers
docker-compose down
```

#### 2.3: Push to Registry

```bash
# Login to Docker Hub
docker login

# Tag image
docker tag cloudsprint-wordpress:latest YOUR_DOCKER_USER/cloudsprint-wordpress:latest

# Push
docker push YOUR_DOCKER_USER/cloudsprint-wordpress:latest

# Verify
docker pull YOUR_DOCKER_USER/cloudsprint-wordpress:latest
```

### Phase 3: CI/CD Pipeline (Day 2-3)

#### 3.1: Setup Jenkins

```bash
cd jenkins

# Start Jenkins with Docker Compose
docker-compose up -d

# Wait for startup (2-3 minutes)
sleep 120

# Get initial admin password
docker exec cloudsprint-jenkins cat /var/jenkins_home/secrets/initialAdminPassword

# Access Jenkins
# Browser: http://localhost:8080/jenkins

# Complete setup:
# 1. Install suggested plugins
# 2. Create first admin user
# 3. Configure Jenkins URL
```

#### 3.2: Configure Jenkins for GitHub

```bash
# In Jenkins web UI:
# 1. Manage Jenkins → Configure System
# 2. GitHub → GitHub Servers → Add
#    - Server API URL: https://api.github.com
#    - Credentials: Create new (GitHub personal token)
#       - Go to https://github.com/settings/tokens
#       - Create token with repo access
#       - Paste in Jenkins credentials
```

#### 3.3: Create Jenkins Pipeline Job

```bash
# In Jenkins web UI:
# 1. New Item → Pipeline
# 2. Name: cloudsprint-wordpress-deploy
# 3. Build Trigger: GitHub hook trigger
# 4. Pipeline → Definition: Pipeline script from SCM
# 5. SCM: Git
#    - Repository: your-github-repo
#    - Branch: main
#    - Script Path: jenkins/Jenkinsfile
# 6. Save
```

#### 3.4: Setup Docker Credentials in Jenkins

```bash
# In Jenkins web UI:
# 1. Manage Jenkins → Manage Credentials
# 2. System → Global credentials
# 3. Add credentials → Username with password
#    - Username: docker-hub-username
#    - Password: docker-hub-token (from https://hub.docker.com)
#    - ID: docker-hub-credentials
```

### Phase 4: Ansible Configuration (Day 2-3)

#### 4.1: Prepare Ansible Inventory

```bash
cd ansible

# Edit inventory for static hosts (initially)
vi inventory/hosts.ini

# Add your EC2 instance IPs:
# [web_servers]
# wordpress-1 ansible_host=10.0.1.10
# wordpress-2 ansible_host=10.0.2.10
# wordpress-3 ansible_host=10.0.3.10

# Test inventory
ansible all -i inventory/hosts.ini -m ping

# Should respond with "pong" for each host
```

#### 4.2: Test Ansible Playbooks

```bash
# Syntax check
ansible-playbook playbooks/site.yml --syntax-check

# Dry-run (show what would happen)
ansible-playbook playbooks/site.yml -i inventory/hosts.ini --check

# Actual run (with verbose output)
ansible-playbook playbooks/site.yml -i inventory/hosts.ini -vvv
```

### Phase 5: Auto Scaling Group Setup (Day 1-2)

#### 5.1: Create Launch Template

```bash
# Terraform automatically creates launch template
# Which includes:
# - Ubuntu 20.04 LTS AMI
# - User data script (installs Docker, Ansible)
# - IAM instance profile (for AWS access)
# - Security group
# - SSH key pair

# Verify in AWS:
# EC2 → Launch Templates → cloudsprint-wordpress-launch-template
```

#### 5.2: Configure Auto Scaling

```bash
# Already configured in Terraform:
# - Min: 2 instances
# - Max: 6 instances
# - Desired: 3 instances
# - Scaling policy: CPU > 70% scale up
# - Scaling policy: CPU < 30% scale down

# Monitor in AWS:
# EC2 → Auto Scaling Groups → cloudsprint-wordpress-asg
# Activity history shows scaling events
```

### Phase 6: First Deployment (Day 4)

#### 6.1: Manual Deployment to First Instance

```bash
# Get first instance IP from ASG
INSTANCE_IP=$(aws ec2 describe-instances \
  --filters "Name=tag:Name,Values=cloudsprint-wordpress" \
  --query 'Reservations[0].Instances[0].PrivateIpAddress' \
  --output text)

# Create test inventory
cat > inventory/test.ini << EOF
[web_servers]
test-wordpress ansible_host=$INSTANCE_IP
EOF

# Deploy to first instance only
ansible-playbook playbooks/site.yml \
  -i inventory/test.ini \
  --limit test-wordpress \
  -vvv

# Verify WordPress is running
curl http://$INSTANCE_IP/

# Check container status
ansible web_servers -i inventory/test.ini -m shell -a "docker ps"
```

#### 6.2: Deploy to All Instances

```bash
# Update inventory with all instances
# Or use dynamic inventory:
# ansible-playbook playbooks/site.yml -i inventory/aws_ec2.yml

# Deploy to all
ansible-playbook playbooks/site.yml \
  -i inventory/aws_ec2.yml \
  -e "docker_image=YOUR_DOCKER_USER/cloudsprint-wordpress:latest" \
  -vv

# Monitor deployment (should take 3-5 minutes)
```

#### 6.3: Verify ALB Health

```bash
# Get ALB Target Group
aws elbv2 describe-target-groups \
  --names cloudsprint-wordpress-tg

# Get target health
TARGET_GROUP_ARN=$(terraform output -raw target_group_arn)
aws elbv2 describe-target-health \
  --target-group-arn $TARGET_GROUP_ARN

# All targets should be "healthy"
```

### Phase 7: DNS & Final Validation (Day 4)

#### 7.1: Get ALB DNS Name

```bash
# Get ALB DNS
ALB_DNS=$(terraform output -raw alb_dns_name)
echo "ALB DNS: $ALB_DNS"

# Test ALB
curl http://$ALB_DNS
```

#### 7.2: Update DNS Records

```bash
# For Route53:
aws route53 change-resource-record-sets \
  --hosted-zone-id YOUR_HOSTED_ZONE_ID \
  --change-batch '{
    "Changes": [{
      "Action": "UPSERT",
      "ResourceRecordSet": {
        "Name": "cloudsprint.example.com",
        "Type": "A",
        "AliasTarget": {
          "HostedZoneId": "'$(terraform output -raw alb_zone_id)'",
          "DNSName": "'$ALB_DNS'",
          "EvaluateTargetHealth": true
        }
      }
    }]
  }'

# For other DNS providers:
# - Create CNAME record pointing to ALB DNS
# - A record (if using alias) pointing to ALB

# Verify DNS
nslookup cloudsprint.example.com

# Wait for propagation (up to 48 hours, usually 5 min)
```

#### 7.3: Final Validation

```bash
# Test website
curl http://cloudsprint.example.com

# Check HTTPS (if configured)
curl https://cloudsprint.example.com

# Test WordPress admin
# Browser: https://cloudsprint.example.com/wp-admin

# Check CloudWatch metrics
# AWS Console → CloudWatch → Dashboards

# Verify ALB targets
aws elbv2 describe-target-health \
  --target-group-arn $(terraform output -raw target_group_arn)

# All should be "healthy"
```

## Deployment Troubleshooting

### Terraform Issues

**Problem:** `terraform init` fails
```bash
# Solution: Check AWS credentials
aws sts get-caller-identity

# Still fails? Try explicit region
terraform init -backend-config="region=us-east-1"
```

**Problem:** `terraform apply` fails with "InvalidParameterValue"
```bash
# Solution: Check variable values
terraform plan -var-file=terraform.tfvars

# Fix terraform.tfvars and retry
```

**Problem:** RDS instance creation timeout
```bash
# RDS can take 10-15 minutes
# Monitor in AWS console: RDS → Instances
# Don't interrupt

# Check status via CLI:
aws rds describe-db-instances \
  --db-instance-identifier cloudsprint-wordpress-db \
  --query 'DBInstances[0].DBInstanceStatus' \
  --output text
```

### Docker Issues

**Problem:** `docker build` fails
```bash
# Solution: Check Dockerfile
dockerfile lint docker/Dockerfile

# Build with verbose output
docker build --no-cache -t name . -v

# Check base image is available
docker pull wordpress:6.4-apache
```

**Problem:** Container won't start
```bash
# Check logs
docker logs container-name

# Inspect image
docker inspect image-name

# Test locally with specific environment
docker run -e WORDPRESS_DB_HOST=test -ti image-name /bin/bash
```

### Ansible Issues

**Problem:** "unreachable" hosts
```bash
# Check SSH connectivity
ssh -i ~/.ssh/cloudsprint-key.pem ec2-user@INSTANCE_IP

# Check security groups allow SSH (port 22)
aws ec2 describe-security-groups --group-ids sg-xxxxx

# If using bastion, SSH through bastion:
ansible-playbook -i inventory/hosts.ini \
  -e 'ansible_ssh_common_args="-o ProxyCommand=\"ssh -W %h:%p -i ~/.ssh/key.pem ec2-user@BASTION_IP\""' \
  playbooks/site.yml
```

**Problem:** "failed" task in playbook
```bash
# Re-run with verbose output
ansible-playbook playbooks/site.yml -i inventory/hosts.ini -vvv

# Run specific task
ansible-playbook playbooks/site.yml -i inventory/hosts.ini --step

# Debug on host
ansible web_servers -i inventory/hosts.ini -m shell -a "docker logs wordpress"
```

### RDS Connectivity Issues

**Problem:** WordPress can't connect to RDS
```bash
# Check RDS security group allows port 3306
aws ec2 authorize-security-group-ingress \
  --group-id sg-xxxxx \
  --protocol tcp \
  --port 3306 \
  --source-security-group-id sg-yyyyy

# Test connectivity from EC2
mysql -h ENDPOINT -u admin -p

# Check RDS status
aws rds describe-db-instances \
  --query 'DBInstances[0].[DBInstanceStatus,DBInstanceIdentifier]'
```

## Rollback Procedures

### Rollback: Docker Image

```bash
# To previous image version
docker pull cloudsprint-wordpress:v1.0

# Update Ansible variable
ansible-playbook playbooks/site.yml \
  -i inventory/aws_ec2.yml \
  -e "docker_image=cloudsprint-wordpress:v1.0"
```

### Rollback: Infrastructure

```bash
# Terraform keeps state history
# To rollback to previous state:

# Get previous state
git log --oneline terraform.tfstate

# Restore previous state
git checkout HEAD~1 -- terraform.tfstate

# Apply
terraform apply

# Or use backup:
cp terraform.tfstate.backup terraform.tfstate
terraform apply
```

### Rollback: Database

```bash
# RDS automated backups (7 days retention)
aws rds describe-db-snapshots \
  --db-instance-identifier cloudsprint-wordpress-db

# Restore to point in time
aws rds restore-db-instance-to-point-in-time \
  --source-db-instance-identifier cloudsprint-wordpress-db \
  --db-instance-identifier cloudsprint-wordpress-db-restored \
  --restore-time 2026-02-09T10:00:00Z

# Update WordPress to point to new database
# Manual for now (RDS custom DNS)
```

## Monitoring During Deployment

### Key Metrics to Watch

1. **ALB Target Health**
   ```bash
   watch -n 5 'aws elbv2 describe-target-health \
     --target-group-arn $(terraform output -raw target_group_arn) \
     --query "TargetHealthDescriptions[*].[Target.Id,TargetHealth.State]" \
     --output table'
   ```

2. **Auto Scaling Group**
   ```bash
   watch -n 5 'aws autoscaling describe-auto-scaling-groups \
     --auto-scaling-group-names cloudsprint-wordpress-asg \
     --query "AutoScalingGroups[0].[MinSize,DesiredCapacity,MaxSize,Instances[*].[InstanceId,HealthStatus]]" \
     --output table'
   ```

3. **CloudWatch Metrics**
   - AWS Console → CloudWatch → Dashboards → CloudSprint

---

**Document Version:** 1.0  
**Last Updated:** February 9, 2026
