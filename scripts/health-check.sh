#!/bin/bash
# CloudSprint Health Check Script
# Run this to quickly diagnose infrastructure health

set -e

echo "═══════════════════════════════════════════════════════"
echo "  CloudSprint Infrastructure Health Check"
echo "═══════════════════════════════════════════════════════"
echo ""

# Colors
GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

check_status() {
  if [ $1 -eq 0 ]; then
    echo -e "${GREEN}✓${NC} $2"
  else
    echo -e "${RED}✗${NC} $2"
    return 1
  fi
}

warn_status() {
  echo -e "${YELLOW}⚠${NC} $1"
}

# AWS Credentials
echo "[1/10] Checking AWS Credentials..."
if aws sts get-caller-identity > /dev/null 2>&1; then
  ACCOUNT=$(aws sts get-caller-identity --query Account --output text)
  check_status 0 "AWS Account: $ACCOUNT"
else
  check_status 1 "AWS Credentials not configured"
fi

# Terraform
echo ""
echo "[2/10] Checking Terraform..."
if command -v terraform &> /dev/null; then
  TF_VERSION=$(terraform version | head -1)
  check_status 0 "$TF_VERSION"
else
  check_status 1 "Terraform not installed"
fi

# Terraform State
echo ""
echo "[3/10] Checking Terraform State..."
if [ -f "terraform/terraform.tfstate" ]; then
  RESOURCES=$(terraform state list | wc -l)
  check_status 0 "Terraform state: $RESOURCES resources"
else
  warn_status "Terraform state not initialized yet"
fi

# Docker
echo ""
echo "[4/10] Checking Docker..."
if command -v docker &> /dev/null; then
  DOCKER_VERSION=$(docker --version)
  check_status 0 "$DOCKER_VERSION"
  
  if docker ps > /dev/null 2>&1; then
    CONTAINERS=$(docker ps -q | wc -l)
    check_status 0 "Docker daemon: running ($CONTAINERS containers)"
  else
    check_status 1 "Docker daemon: not responding"
  fi
else
  check_status 1 "Docker not installed"
fi

# Ansible
echo ""
echo "[5/10] Checking Ansible..."
if command -v ansible &> /dev/null; then
  ANSIBLE_VERSION=$(ansible --version | head -1)
  check_status 0 "$ANSIBLE_VERSION"
else
  check_status 1 "Ansible not installed"
fi

# AWS Resources
echo ""
echo "[6/10] Checking AWS VPC..."
VPC_COUNT=$(aws ec2 describe-vpcs --filters "Name=tag:Project,Values=CloudSprint" --query 'Vpcs | length(@)' 2>/dev/null || echo "0")
if [ "$VPC_COUNT" -gt 0 ]; then
  VPC_ID=$(aws ec2 describe-vpcs --filters "Name=tag:Project,Values=CloudSprint" --query 'Vpcs[0].VpcId' --output text)
  check_status 0 "VPC: $VPC_ID"
else
  warn_status "VPC not found (may not be deployed yet)"
fi

# RDS
echo ""
echo "[7/10] Checking RDS Database..."
RDS_COUNT=$(aws rds describe-db-instances --query 'DBInstances | length(@)' 2>/dev/null || echo "0")
if [ "$RDS_COUNT" -gt 0 ]; then
  RDS_ID=$(aws rds describe-db-instances --query 'DBInstances[0].DBInstanceIdentifier' --output text)
  RDS_STATUS=$(aws rds describe-db-instances --db-instance-identifier "$RDS_ID" --query 'DBInstances[0].DBInstanceStatus' --output text)
  check_status 0 "RDS: $RDS_ID ($RDS_STATUS)"
else
  warn_status "RDS instance not found (may not be deployed yet)"
fi

# EC2 Instances
echo ""
echo "[8/10] Checking EC2 Instances..."
INSTANCE_COUNT=$(aws ec2 describe-instances --filters "Name=tag:Project,Values=CloudSprint" --query 'Reservations[*].Instances | length(@)' 2>/dev/null || echo "0")
if [ "$INSTANCE_COUNT" -gt 0 ]; then
  check_status 0 "EC2 Instances: $INSTANCE_COUNT running"
  aws ec2 describe-instances \
    --filters "Name=tag:Project,Values=CloudSprint" \
    --query 'Reservations[*].Instances[*].[InstanceId,State.Name,InstanceType,PrivateIpAddress]' \
    --output table
else
  warn_status "No EC2 instances found (may not be deployed yet)"
fi

# ALB
echo ""
echo "[9/10] Checking Application Load Balancer..."
ALB_COUNT=$(aws elbv2 describe-load-balancers --query 'LoadBalancers | length(@)' 2>/dev/null || echo "0")
if [ "$ALB_COUNT" -gt 0 ]; then
  ALB_DNS=$(aws elbv2 describe-load-balancers --query 'LoadBalancers[0].DNSName' --output text)
  check_status 0 "ALB: $ALB_DNS"
else
  warn_status "ALB not found (may not be deployed yet)"
fi

# CloudWatch
echo ""
echo "[10/10] Checking CloudWatch..."
LOG_GROUPS=$(aws logs describe-log-groups --query 'logGroups | length(@)' 2>/dev/null || echo "0")
if [ "$LOG_GROUPS" -gt 0 ]; then
  check_status 0 "CloudWatch Log Groups: $LOG_GROUPS"
else
  warn_status "No CloudWatch log groups found"
fi

# Summary
echo ""
echo "═══════════════════════════════════════════════════════"
echo "  Health Check Complete"
echo "═══════════════════════════════════════════════════════"
echo ""
echo "For detailed troubleshooting, see:"
echo "  - docs/TROUBLESHOOTING.md"
echo "  - docs/DEPLOYMENT_GUIDE.md"
echo ""
