# CloudSprint Deployment Checklist

**Team:** ________________________  
**Date Started:** ________________________  
**Target Completion:** February 13, 2026

---

## PRE-DEPLOYMENT (Before Feb 10)

### AWS Account Setup
- [ ] AWS account created
- [ ] AWS credentials configured: `aws configure`
- [ ] Verify credentials: `aws sts get-caller-identity`
- [ ] S3 bucket created: `cloudsprint-terraform-state`
- [ ] S3 versioning enabled
- [ ] IAM users created for team members

### Team Setup
- [ ] Team Lead assigned: ______________________
- [ ] Infrastructure Eng assigned: ______________________
- [ ] CI/CD Eng assigned: ______________________
- [ ] DevOps Eng assigned: ______________________
- [ ] QA/Operations assigned: ______________________
- [ ] Daily standup scheduled (time): ______________________
- [ ] Slack channels created
- [ ] GitHub repository created
- [ ] GitHub repository access granted

### Prerequisites Installation
- [ ] Terraform >= 1.0: `terraform --version`
- [ ] AWS CLI >= 2.0: `aws --version`
- [ ] Docker installed: `docker --version`
- [ ] Ansible 2.10+: `ansible --version`
- [ ] Git installed: `git --version`
- [ ] SSH key generated: `ssh-keygen -t rsa -b 4096`

### Configuration
- [ ] `terraform/terraform.tfvars` customized
- [ ] `jenkins/Jenkinsfile` updated
- [ ] `ansible/inventory/hosts.ini` prepared
- [ ] `.gitignore` reviewed
- [ ] GitHub documentation reviewed
- [ ] Health check script tested: `bash scripts/health-check.sh`

---

## DAY 1: INFRASTRUCTURE FOUNDATION

### Morning (09:00-12:00)

**Kickoff Meeting**
- [ ] Team standup (30 min)
- [ ] Review ARCHITECTURE.md (15 min)
- [ ] Assign tasks (15 min)
- [ ] Verify prerequisites (30 min)

**Terraform Initialization (Person 1)**
- [ ] Initialize Terraform: `terraform init`
- [ ] Validate configuration: `terraform validate`
- [ ] Generate plan: `terraform plan -out=tfplan`
- [ ] Review plan output carefully
- [ ] Address any validation errors

**Infrastructure Engineer Tasks (Person 2)**
- [ ] Review security group design
- [ ] Review VPC subnet design
- [ ] Review RDS configuration
- [ ] Peer review Terraform variables

**Remaining Team**
- [ ] Review documentation
- [ ] Prepare Jenkins server environment
- [ ] Prepare Docker build environment
- [ ] Setup monitoring dashboards

### Afternoon (14:00-17:00)

**Infrastructure Deployment (Person 1 + Person 2)**
- [ ] Apply Terraform: `terraform apply tfplan`
- [ ] Wait for deployment (15-20 min)
- [ ] Verify VPC created
- [ ] Verify security groups created
- [ ] Verify RDS starting (may take 15+ min)
- [ ] Save outputs: `terraform output -json > infrastructure.json`
- [ ] Document infrastructure IDs

**Day 1 Verification**
- [ ] Check AWS Console - VPC created
- [ ] Check AWS Console - Subnets created
- [ ] Check AWS Console - Security groups created
- [ ] Check AWS Console - RDS provisioning started
- [ ] Check AWS Console - ALB created
- [ ] All team members can see infrastructure

**End of Day 1**
- [ ] Infrastructure deployed ✓
- [ ] No major blockers
- [ ] RDS ready or nearly ready
- [ ] Team understands architecture

### Problem Log (Day 1)
Issues encountered:
1. ___________________________________
   Resolution: ___________________________

---

## DAY 2: CONTAINERS & CI/CD

### Morning (09:00-12:00)

**Docker Build (Person 4)**
- [ ] Build image: `docker build -t cloudsprint-wordpress:latest .`
- [ ] Test locally: `docker run -p 8080:80 ...`
- [ ] Verify container runs
- [ ] Tag image with version
- [ ] Push to registry: `docker push ...`

**Jenkins Setup (Person 3)**
- [ ] Start Jenkins: `docker-compose up -d` (jenkins/)
- [ ] Access Jenkins UI: http://localhost:8080/jenkins
- [ ] Complete initial setup
- [ ] Install required plugins
- [ ] Create admin user
- [ ] Configure GitHub webhooks
- [ ] Add Docker registry credentials

**Ansible Preparation (Person 4)**
- [ ] Review playbooks
- [ ] Check syntax: `ansible-playbook --syntax-check playbooks/site.yml`
- [ ] Update inventory with RDS endpoint
- [ ] Test connectivity (manual SSH test)

### Afternoon (14:00-17:00)

**Jenkins Pipeline Setup (Person 3)**
- [ ] Create new pipeline job
- [ ] Configure Git repository
- [ ] Add Jenkinsfile from SCM
- [ ] Configure GitHub webhook
- [ ] Test manual build
- [ ] Verify Docker image build
- [ ] Verify image push works

**Ansible Testing (Person 4)**
- [ ] Run syntax check
- [ ] Run dry-run: `--check`
- [ ] Address any errors
- [ ] Document variables
- [ ] Prepare for deployment

**Testing & Validation**
- [ ] Docker image builds successfully
- [ ] Docker container starts and runs
- [ ] WordPress container health check passes
- [ ] Jenkins pipeline can trigger builds
- [ ] Ansible playbooks pass syntax check
- [ ] No critical blockers

**End of Day 2**
- [ ] Docker image ready ✓
- [ ] Jenkins operational ✓
- [ ] Ansible playbooks ready ✓
- [ ] All components tested ✓

### Problem Log (Day 2)
Issues encountered:
1. ___________________________________
   Resolution: ___________________________

---

## DAY 3: AUTOMATION & TESTING

### Morning (09:00-12:00)

**Load Testing (Person 5)**
- [ ] Install locust or JMeter
- [ ] Create load test script
- [ ] Start with 50 concurrent users
- [ ] Monitor CPU usage
- [ ] Monitor memory usage
- [ ] Monitor RDS connections
- [ ] Watch for auto-scaling events
- [ ] Document scaling behavior

**Ansible Deployment Testing (Person 4)**
- [ ] Create test inventory
- [ ] Deploy to test instance (if available)
- [ ] Verify container runs
- [ ] Verify health checks pass
- [ ] Verify logs accessible
- [ ] Test idempotency (run playbook twice)
- [ ] Document any issues

**Jenkins Pipeline Testing (Person 3)**
- [ ] Trigger manual build
- [ ] Monitor all pipeline stages
- [ ] Verify Docker build works
- [ ] Verify image tests pass
- [ ] Verify image pushed to registry
- [ ] Verify Ansible triggered
- [ ] Monitor Ansible execution
- [ ] Verify containers deployed
- [ ] Verify website accessible

### Afternoon (14:00-17:00)

**Full Integration Test**
- [ ] All systems working together
- [ ] Load test showing scaling works
- [ ] Containers healthy
- [ ] Database responsive
- [ ] Monitoring dashboards populated
- [ ] Alarms configured and tested
- [ ] Documentation updated

**Day 3 Verification**
- [ ] Auto-scaling verified ✓
- [ ] Load test successful ✓
- [ ] Jenkins pipeline end-to-end works ✓
- [ ] Ansible playbooks work ✓
- [ ] Monitoring functional ✓
- [ ] Team trained on processes

**End of Day 3**
- [ ] All systems integrated ✓
- [ ] Load testing completed ✓
- [ ] Failover testing done ✓
- [ ] Ready for go-live ✓

### Problem Log (Day 3)
Issues encountered:
1. ___________________________________
   Resolution: ___________________________

---

## DAY 4: GO LIVE

### Morning (08:00-10:00)

**Pre-Deployment Checklist**
- [ ] All infrastructure healthy
- [ ] RDS accepting connections
- [ ] All instances in ASG healthy
- [ ] ALB targets healthy
- [ ] CloudWatch alarms configured
- [ ] Monitoring dashboard live
- [ ] Team briefed on deployment
- [ ] Rollback procedure reviewed
- [ ] On-call assignments made

**First Instance Deployment (Person 4 + Person 1)**
- [ ] Target first ASG instance
- [ ] Deploy manually: `ansible-playbook -i inventory/test.ini ...`
- [ ] Verify container running
- [ ] Verify WordPress accessible
- [ ] Verify database accessible
- [ ] Monitor logs for errors
- [ ] Health check passing: ✓

### Mid-Day (10:00-14:00)

**Full Deployment (Person 4 + All Team)**
- [ ] Deploy to all instances
- [ ] Monitor deployment progress
- [ ] Watch for errors in logs
- [ ] Monitor CPU/memory usage
- [ ] Verify containers starting
- [ ] Health checks passing
- [ ] Monitor ALB target health

**Health Verification (Person 2 + Person 5)**
- [ ] Check ALB target health
- [ ] Test direct instance access
- [ ] Verify RDS connectivity
- [ ] Check CloudWatch metrics
- [ ] Verify logs flowing
- [ ] Test WordPress admin access

### Afternoon (14:00-16:30)

**DNS Cutover (Person 1 + Person 2)**
- [ ] Get ALB DNS name: `terraform output alb_dns_name`
- [ ] Update DNS records (Route53 or provider)
- [ ] Verify DNS propagation
- [ ] Test domain resolution
- [ ] Website accessible via domain

**Final Validation (Person 5)**
- [ ] Homepage loads: ✓
- [ ] WordPress admin accessible: ✓
- [ ] Create test post: ✓
- [ ] Upload test image: ✓
- [ ] Comment on post: ✓
- [ ] Run load test (50 users, 5 min): ✓
- [ ] Verify auto-scaling: ✓
- [ ] Monitor response times: ✓
- [ ] Check error rates: 0%

**Documentation & Handoff (Person 5)**
- [ ] Create final runbooks
- [ ] Document troubleshooting steps
- [ ] Create on-call guide
- [ ] Document escalation path
- [ ] Create incident response playbook
- [ ] Train operations team

### Evening (16:30-17:30)

**Deployment Review**
- [ ] Celebrate success! 🎉
- [ ] Document lessons learned
- [ ] Review any issues encountered
- [ ] Plan improvements
- [ ] Discuss post-deployment tasks

**Expected Outcomes**
- [ ] Website live at yourdomain.com ✓
- [ ] All instances running containers ✓
- [ ] Auto-scaling verified ✓
- [ ] Monitoring operational ✓
- [ ] Alarms working ✓
- [ ] Team trained ✓
- [ ] Runbooks created ✓

### Problem Log (Day 4)
Issues encountered:
1. ___________________________________
   Resolution: ___________________________

---

## POST-DEPLOYMENT (Feb 13+ evening & beyond)

### Immediate (First 24 hours)
- [ ] Monitor system every 2 hours
- [ ] Check error logs
- [ ] Watch CPU/memory usage
- [ ] Verify backups running
- [ ] Monitor user access patterns
- [ ] Check for any alarms triggered

### First Week
- [ ] Daily monitoring continues
- [ ] Weekly backup test
- [ ] Document any incidents
- [ ] Monitor cost usage
- [ ] Get team feedback
- [ ] Plan optimization improvements

### First Month
- [ ] Monthly scaling review
- [ ] Cost optimization recommendations
- [ ] Security audit
- [ ] Performance tuning
- [ ] Capacity planning for growth

---

## TEAM SIGN-OFF

| Role | Name | Signature | Date |
|------|------|-----------|------|
| Team Lead | _________________ | _________________ | _______ |
| Infra Eng | _________________ | _________________ | _______ |
| CI/CD Eng | _________________ | _________________ | _______ |
| DevOps Eng | _________________ | _________________ | _______ |
| QA/Ops | _________________ | _________________ | _______ |

---

## NOTES

General issues/blockers to track:
- ___________________________________
- ___________________________________
- ___________________________________
- ___________________________________

---

**Print this checklist and post in team area**  
**Mark items as completed daily**  
**Review at daily standup (09:00 UTC)**

---

**CloudSprint Project Deployment Checklist v1.0**  
**Created:** February 9, 2026
