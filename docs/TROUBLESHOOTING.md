# CloudSprint Troubleshooting Guide

## Quick Diagnostics Command

```bash
# Run this to check overall system health
./scripts/health-check.sh
```

---

## Terraform Issues

### Issue: `terraform init` fails with "backend initialization required"

**Symptoms:**
```
Error: error reading config for module root: Invalid variable declaration: "db_password"
```

**Solutions:**
1. Ensure S3 bucket exists
2. Check AWS credentials: `aws s3 ls`
3. Create DynamoDB table for locks:
   ```bash
   aws dynamodb create-table \
     --table-name terraform-lock \
     --attribute-definitions AttributeName=LockID,AttributeType=S \
     --key-schema AttributeName=LockID,KeyType=HASH \
     --billing-mode PAY_PER_REQUEST
   ```

### Issue: `terraform apply` fails with "version constraints conflict"

**Symptoms:**
```
Error: Requirements conflict: ...
```

**Solution:**
Update Terraform version:
```bash
# Check current version
terraform version

# Update (macOS with Homebrew)
brew upgrade terraform

# Or download from: https://www.terraform.io/downloads.html
```

### Issue: RDS creation times out

**Symptoms:**
```
Error: RDS creation not completing after 30 minutes
```

**Solution:**
```bash
# RDS can legitimately take 15-20 minutes
# Monitor progress:
aws rds describe-db-instances \
  --db-instance-identifier cloudsprint-wordpress-db \
  --query 'DBInstances[0].[DBInstanceStatus, ActivityDescription]' \
  --output text

# Status should go from: creating → available
```

### Issue: Security Group rule conflicts

**Symptoms:**
```
Error: InvalidGroupId.Malformed: The id 'sg-xxxxx' does not exist
```

**Solution:**
```bash
# Check if security group exists
aws ec2 describe-security-groups --group-ids sg-xxxxx

# If not found, check Terraform state
terraform state show aws_security_group.alb

# Refresh state
terraform refresh
```

---

## Docker Issues

### Issue: Docker image build fails

**Symptoms:**
```
Step 5/10 : RUN docker-php-ext-install mysqli  (error)
ERROR: Service 'wordpress' failed to build
```

**Solutions:**

1. Check Docker daemon:
   ```bash
   docker version
   # If fails, ensure Docker Desktop is running
   ```

2. Clear Docker cache:
   ```bash
   docker builder prune
   docker build --no-cache -t cloudsprint-wordpress:latest .
   ```

3. Check base image:
   ```bash
   docker pull wordpress:6.4-apache  # Update to match Dockerfile
   ```

4. Increase Docker resources (if Docker Desktop):
   - Preferences → Resources → Memory: 4GB+
   - Disk image size: 50GB+

### Issue: Container fails to start

**Symptoms:**
```
docker run cloudsprint-wordpress:latest
Error response from daemon: network bridge not found
```

**Solutions:**

1. Check Docker is running:
   ```bash
   docker ps
   docker system info
   ```

2. Recreate networks:
   ```bash
   docker network ls
   docker network rm cloudsprint  # Remove old
   docker-compose up --force-recreate
   ```

3. Check logs:
   ```bash
   docker logs container-id
   # Look for permission errors, missing env vars
   ```

### Issue: Docker Hub login fails

**Symptoms:**
```
Error response from daemon: Get "https://registry-1.docker.io/v2/": 
unauthorized: incorrect username or password
```

**Solutions:**

1. Create personal access token (not password):
   - https://hub.docker.com/settings/security
   - Create token with read/write permissions

2. Login with token:
   ```bash
   docker logout
   docker login --username YOUR_USERNAME
   # Paste token when prompted for password
   ```

3. Verify:
   ```bash
   cat ~/.docker/config.json
   # Should have your auth token
   ```

---

## Ansible Issues

### Issue: SSH connection refused

**Symptoms:**
```
fatal: [10.0.1.10]: UNREACHABLE! => {
  "msg": "Failed to connect to the host via ssh: 
  Permission denied (publickey,gssapi-keyex,gssapi-with-mic)."
}
```

**Solutions:**

1. Check SSH key permissions:
   ```bash
   chmod 600 ~/.ssh/cloudsprint-key.pem
   chmod 700 ~/.ssh
   ```

2. Check key is correct:
   ```bash
   # Get public key from AWS EC2 instance
   aws ec2-instance-connect send-ssh-public-key \
     --instance-id i-xxxxx \
     --os-user ec2-user \
     --ssh-public-key file:///path/to/key.pub
   ```

3. Test connectivity manually:
   ```bash
   ssh -i ~/.ssh/cloudsprint-key.pem ec2-user@10.0.1.10
   # If fails, check:
   #  - Security group allows port 22
   #  - Instance is running
   #  - Correct username (ec2-user for Amazon Linux)
   ```

4. Use AWS Systems Manager Session Manager (no SSH needed):
   ```bash
   aws ssm start-session --target i-xxxxx
   # Requires IAM role on instance
   ```

### Issue: Task fails with "unsupported parameter type"

**Symptoms:**
```
fatal: [host]: FAILED! => {
  "msg": "unsupported parameter type 
  object for parameter values, value: {...}"
}
```

**Solution:**
```bash
# Usually a JSON parsing issue
# Fix: Use | and pipe notation

# Instead of:
environment: VAR={{ var }}

# Use:
environment: VAR="{{ var }}"

# Or in YAML:
env_vars:
  - VAR={{ var }}
```

### Issue: Docker not found on target host

**Symptoms:**
```
fatal: [host]: FAILED! => {
  "msg": "Failed to import docker or docker-py. 
  You must either install these modules"
}
```

**Solution:**
Ansible Docker role didn't finish. Check:
```bash
# SSH to host and verify Docker installed
ssh -i ~/.ssh/key.pem ec2-user@HOST
docker --version

# If not installed, run docker role only
ansible-playbook playbooks/docker.yml -i inventory/hosts.ini

# Then continue with full playbook
ansible-playbook playbooks/site.yml -i inventory/hosts.ini
```

### Issue: Idempotency broken - task fails on 2nd run

**Symptoms:**
```
RUN 1: ok
RUN 2: fatal - [host]: FAILED!
```

**Solution:**
Add idempotency:
```yaml
# Bad (not idempotent):
- name: Start container
  shell: docker run -d ...

# Good (idempotent):
- name: Start container
  docker_container:
    name: wordpress
    state: started
    restart_policy: always
```

---

## RDS Database Issues

### Issue: Can't connect to RDS database

**Symptoms:**
```
ERROR 2003 (HY000): Can't connect to MySQL server on 'db-xxxxx.rds.amazonaws.com' (110)
```

**Solutions:**

1. Check security group:
   ```bash
   aws ec2 describe-security-groups --group-ids sg-xxxxx
   # Should have rule: IpProtocol: tcp, FromPort: 3306, ToPort: 3306
   ```

2. Add rule if missing:
   ```bash
   aws ec2 authorize-security-group-ingress \
     --group-id sg-yyyyy \
     --protocol tcp \
     --port 3306 \
     --source-security-group-id sg-xxxxx  # EC2 security group
   ```

3. Check RDS availability:
   ```bash
   aws rds describe-db-instances \
     --db-instance-identifier cloudsprint-wordpress-db \
     --query 'DBInstances[0].DBInstanceStatus'
   # Should be: available
   ```

4. Test connectivity with mysql-client:
   ```bash
   mysql -h ENDPOINT -u admin -p -D wordpress
   # If fails with "Error 2003", RDS not ready or not publicly accessible
   ```

### Issue: WordPress "Error establishing database connection"

**Symptoms:**
```
WordPress displays: Error establishing a database connection
```

**Solutions:**

1. Verify environment variables in container:
   ```bash
   ssh -i key.pem ec2-user@INSTANCE
   docker exec wordpress env | grep WORDPRESS_DB
   ```

2. Check database password in Secrets Manager:
   ```bash
   aws secretsmanager get-secret-value \
     --secret-id cloudsprint/rds/wordpress/password
   ```

3. Test from container:
   ```bash
   docker exec wordpress mysql \
     -h ENDPOINT \
     -u admin \
     -pPASSWORD \
     -D wordpress \
     -e "SELECT 1"
   ```

4. Check WordPress config:
   ```bash
   docker exec wordpress cat /var/www/html/wp-config.php | grep DB_
   ```

### Issue: RDS slow query log not appearing

**Symptoms:**
```
No slow query logs in CloudWatch
```

**Solution:**
```bash
# Check RDS parameter group
aws rds describe-db-parameters \
  --db-parameter-group-name cloudsprint-wordpress \
  --query 'Parameters[?ParameterName==`slow_query_log`]'

# Enable if disabled
aws rds modify-db-parameter-group \
  --db-parameter-group-name GROUP \
  --parameters ParameterName=slow_query_log,ParameterValue=1,ApplyMethod=immediate
```

---

## ALB & Network Issues

### Issue: Targets keep going unhealthy

**Symptoms:**
```
Target Health: Unhealthy (HTTP 502)
```

**Solutions:**

1. Check target status:
   ```bash
   aws elbv2 describe-target-health \
     --target-group-arn TARGET_GROUP_ARN \
     --query 'TargetHealthDescriptions[*].[Target.Id,TargetHealth.Reason]'
   ```

2. Check ALB can reach targets:
   ```bash
   # SSH to EC2 instance
   ssh -i key.pem ec2-user@INSTANCE
   
   # Verify port 80 is open
   curl http://localhost
   
   # Check container running
   docker ps | grep wordpress
   ```

3. Increase health check timeout:
   ```hcl
   # In terraform/load_balancer.tf
   health_check {
     timeout = 10  # Increase from 3
   }
   
   terraform apply
   ```

### Issue: ALB DNS not resolving

**Symptoms:**
```
nslookup: can't resolve 'cloudsprint-alb-xxx.elb.us-east-1.amazonaws.com'
```

**Solution:**
DNS is correct from AWS, but might need time to propagate:
```bash
# Test directly with IP (if you have it)
curl http://IP_ADDRESS

# Wait 5 minutes and retry
sleep 300
nslookup cloudsprint-alb-xxx.elb.us-east-1.amazonaws.com
```

### Issue: High latency through ALB

**Symptoms:**
```
Response time > 5 seconds
```

**Solutions:**

1. Check target response time:
   ```bash
   # AWS Console → CloudWatch → Metrics
   # Look for: TargetResponseTime
   ```

2. Check RDS connection latency:
   ```bash
   # Inside container
   docker exec wordpress mysql \
     -h ENDPOINT \
     -u admin -p \
     -e "SELECT COUNT(*) FROM information_schema.tables"
   ```

3. Increase container resources:
   ```hcl
   # In terraform/autoscaling.tf
   instance_type = "t3.large"  # Larger instance
   
   terraform apply
   ```

---

## CloudWatch & Monitoring

### Issue: No metrics appearing in CloudWatch

**Symptoms:**
```
CloudWatch Dashboard shows: No data
```

**Solutions:**

1. Create CloudWatch log group:
   ```bash
   aws logs create-log-group --log-group-name /aws/ec2/cloudsprint-wordpress
   ```

2. Check instance IAM role:
   ```bash
   ssh -i key.pem ec2-user@INSTANCE
   curl http://169.254.169.254/latest/meta-data/iam/info
   ```

3. Install CloudWatch agent:
   ```bash
   # Inside instance
   sudo yum install -y amazon-cloudwatch-agent
   ```

4. Check logs are flowing:
   ```bash
   aws logs describe-log-streams \
     --log-group-name /aws/ec2/cloudsprint-wordpress
   ```

---

## General Debugging Commands

### Check All Component Status

```bash
# Terraform state
terraform show

# AWS Infrastructure
aws ec2 describe-instances --query 'Reservations[*].Instances[*].[InstanceId,State.Name,PrivateIpAddress]' --output table

# RDS
aws rds describe-db-instances --query 'DBInstances[*].[DBInstanceIdentifier,DBInstanceStatus,Endpoint.Address]' --output table

# ALB
aws elbv2 describe-load-balancers --query 'LoadBalancers[*].[LoadBalancerName,State.Code,DNSName]' --output table

# Ansible inventory
ansible all -i inventory/aws_ec2.yml --list-hosts

# Docker containers
docker ps -a --format "table {{.Names}}\t{{.Status}}\t{{.Ports}}"
```

### View Logs

```bash
# Terraform logs
TF_LOG=DEBUG terraform apply  # Verbose logging

# Docker logs
docker logs -f container-name

# Ansible debugging
ansible-playbook -vvv playbooks/site.yml

# CloudWatch logs
aws logs tail /aws/ec2/cloudsprint-wordpress --follow

# RDS slow query log
aws logs tail /aws/rds/instance/cloudsprint-wordpress-db/slowquery --follow
```

---

## When to Escalate

| Issue | Escalate To | Wait Time |
|-------|---|---|
| Terraform syntax error | Team Lead | 5 min |
| Docker build failure | DevOps Engineer | 10 min |
| Ansible SSH issue | Infrastructure Eng | 5 min |
| RDS connection error | Infrastructure Eng | 15 min |
| ALB unhealthy targets | DevOps + Infra Eng | 10 min |
| CloudWatch no data | QA/Operations | 20 min |

---

**Document Version:** 1.0  
**Last Updated:** February 9, 2026  
**Next Review:** After first production deployment
