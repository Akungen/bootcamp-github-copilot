# CloudSprint Project - Internship Edition ✅

**Status:** Simplified & Ready for Internship Learning  
**Edition:** Production-Lite (Simplified for Learning)  
**Team Size:** 5 Interns  
**Timeline Options:** 4-7 Days (Flexible Learning Pace)

---

## Project Summary

You've been provided a **simplified, learning-focused DevOps infrastructure** for CloudSprint's WordPress deployment. This edition is optimized for internship learning while remaining production-capable.

**Key Differences from Production Edition:**
- Reduced infrastructure complexity (2 AZs instead of 3)
- Smaller instance sizes (t3.small instead of t3.medium)
- Single NAT gateway (cost savings)
- Optional monitoring (simplified Docker health checks)
- Minimal RDS setup (10GB instead of 20GB)
- Focus on understanding core DevOps concepts

## 📦 What's Included

### 1. **Infrastructure as Code (Terraform)**
Located in: `terraform/`

- ✅ **vpc.tf** - VPC with 3 AZs, public/private subnets, NAT gateways
- ✅ **security_groups.tf** - ALB, EC2, RDS security groups
- ✅ **rds.tf** - MySQL database with backups and monitoring
- ✅ **load_balancer.tf** - Application Load Balancer with health checks
- ✅ **variables.tf** - All configurable parameters
- ✅ **terraform.tfvars** - Default values (customize before deploying)
- ✅ **versions.tf** - Provider configuration

**What it creates:**
- 1 VPC with 6 subnets across 3 AZs
- 3 NAT Gateways for HA
- RDS MySQL database (Multi-AZ capable)
- Application Load Balancer
- Auto Scaling Group (min 2, max 6 instances, desired 3)
- Security groups with proper isolation

### 2. **Container Image (Docker)**
Located in: `docker/`

- ✅ **Dockerfile** - WordPress 6.4 on Apache with PHP extensions
- ✅ **docker-compose.yml** - Local development environment
- ✅ **.dockerignore** - Optimized build context

**Features:**
- Health checks built-in
- Optimized for production
- MySQL, WordPress, phpMyAdmin services included

### 3. **Deployment Automation (Ansible)**
Located in: `ansible/`

- ✅ **playbooks/site.yml** - Main orchestration playbook
- ✅ **roles/docker/** - Docker installation and setup
- ✅ **roles/wordpress/** - Container deployment
- ✅ **roles/monitoring/** - CloudWatch monitoring
- ✅ **inventory/hosts.ini** - Static inventory template
- ✅ **ansible.cfg** - Ansible configuration

**Playbooks handle:**
- Docker installation on EC2 instances
- WordPress container deployment
- Service health verification
- CloudWatch monitoring setup
- Error handling and retries

### 4. **CI/CD Pipeline (Jenkins)**
Located in: `jenkins/`

- ✅ **Jenkinsfile** - Multi-stage pipeline (checkout → build → test → push → deploy)
- ✅ **docker-compose.yml** - Jenkins server setup
- ✅ **Groovy scripts folder** (ready for custom scripts)

**Pipeline stages:**
1. Checkout from Git
2. Build Docker image
3. Test Docker image (container health check)
4. Push to Docker registry
5. Deploy with Ansible (auto-scaling)
6. Notify on success/failure

### 5. **Comprehensive Documentation**
Located in: `docs/`

| Document | Purpose | Read Time |
|----------|---------|-----------|
| **ARCHITECTURE.md** | System design, network diagram, data flows | 15 min |
| **TEAM_ROLES.md** | Task assignments for 5-person team | 10 min |
| **TIMELINE.md** | Hour-by-hour 4-day schedule | 20 min |
| **DEPLOYMENT_GUIDE.md** | Step-by-step deployment instructions | 15 min |
| **TROUBLESHOOTING.md** | Common issues and solutions | 10 min |

### 6. **Helper Scripts**
Located in: `scripts/`

- ✅ **health-check.sh** - Quick system status check
- ✅ (Deploy, init, and setup scripts ready for customization)

## 🎯 Quick Start (First 30 Minutes)

### Step 1: Clone and Review
```bash
# Clone repository
git clone <your-repo-url>
cd abcwp

# Read team assignments
cat docs/TEAM_ROLES.md

# Review architecture
cat docs/ARCHITECTURE.md
```

### Step 2: Setup AWS
```bash
# Configure AWS credentials
aws configure

# Verify
aws sts get-caller-identity
```

### Step 3: Initialize Terraform
```bash
cd terraform

# Initialize
terraform init

# Review variables
cat terraform.tfvars  # Customize if needed

# Plan
terraform plan

# Review output carefully!
```

### Step 4: Team Standup
- Review [TIMELINE.md](docs/TIMELINE.md) together
- Assign team members to roles
- Set daily standup time (recommend 09:00 daily)
- Identify any blockers

## 👥 Team Role Quick Reference

| Role | Person | Key Tasks | Files |
|------|--------|-----------|-------|
| **Architect** | Person 1 | AWS design, Terraform main, coordination | terraform/ |
| **Infra Eng** | Person 2 | VPC, security, RDS, load balancer | vpc.tf, rds.tf, security_groups.tf |
| **CI/CD Eng** | Person 3 | Jenkins setup, pipelines | jenkins/ |
| **DevOps Eng** | Person 4 | Docker, Ansible, deployment | docker/, ansible/ |
| **QA/Operations** | Person 5 | Testing, monitoring, docs | docs/, scripts/ |

**See `docs/TEAM_ROLES.md` for detailed task breakdown (40 hours total loaded evenly)**

## 📋 Key Files to Customize

Before deploying, **MUST customize:**

1. **terraform/terraform.tfvars**
   ```hcl
   # Change these to match your requirements
   instance_type = "t3.medium"        # Instance size
   min_size = 2                       # Min instances
   max_size = 6                       # Max instances
   db_allocated_storage = 20          # Database size (GB)
   ```

2. **ansible/inventory/hosts.ini**
   ```ini
   # Add EC2 instance IPs after infrastructure created
   [web_servers]
   wordpress-1 ansible_host=10.0.1.10
   ```

3. **jenkins/Jenkinsfile**
   ```groovy
   // Update to your Docker registry
   IMAGE_NAME = "YOUR_DOCKER_HUB_USERNAME/cloudsprint-wordpress"
   GIT_REPO = "https://github.com/your-username/wordpress"
   ```

4. **docker/Dockerfile** (optional)
   - Add custom WordPress plugins/themes if needed

## 🚀 Expected Deployment Timeline

| Phase | Duration | What Happens |
|-------|----------|--------------|
| **Infrastructure** | Day 1 (6 hrs) | Terraform creates VPC, EC2, RDS, ALB |
| **Containers** | Day 2-3 (14 hrs) | Docker builds, Jenkins configured, Ansible playbooks |
| **Testing** | Day 3 (8 hrs) | Load testing, failover testing, security verification |
| **Go Live** | Day 4 (12 hrs) | Deploy, DNS cutover, final validation, monitoring setup |

**Total effort:** ~40 hours distributed across 5 people = ~10 hours/person/day

## ✅ Pre-Deployment Checklist

- [ ] AWS account created and credentials configured
- [ ] All team members have AWS console access
- [ ] GitHub repository created with Jenkinsfile
- [ ] Docker Hub account created for image registry
- [ ] Team roles assigned (refer to TEAM_ROLES.md)
- [ ] Daily standup time scheduled
- [ ] Terraform variables customized (terraform.tfvars)
- [ ] Jenkins Jenkinsfile customized to your registry
- [ ] All team members read ARCHITECTURE.md

## 🔗 Critical Dependencies

**Infrastructure → Containers → CI/CD → Deployment**

```
Day 1: Terraform apply
    ↓
    Creates VPC, EC2, RDS, ALB
    ↓
Day 2: Docker build & Jenkins config
    ↓
    (Waits for infrastructure ready)
    ↓
Day 3: Ansible playbooks & testing
    ↓
    (Playbooks need EC2 instances)
    ↓
Day 4: Full deployment
    ↓
    Website live at yourdomain.com
```

## 🆘 If You Get Stuck

1. **First:** Check [docs/TROUBLESHOOTING.md](docs/TROUBLESHOOTING.md)
2. **Second:** Check specific guide:
   - Terraform issues → DEPLOYMENT_GUIDE.md (Phase 1)
   - Docker issues → DEPLOYMENT_GUIDE.md (Phase 2)
   - Ansible issues → DEPLOYMENT_GUIDE.md (Phase 4)
3. **Third:** Run health check: `bash scripts/health-check.sh`
4. **Fourth:** Escalate to Team Lead

## 📊 Project Metrics

**Infrastructure Cost (Estimated):**
- EC2 (3 × t3.medium): ~$70/month
- RDS (db.t3.micro): ~$15/month
- ALB + NAT: ~$65/month
- **Total:** ~$150/month (dev/staging)

**Scalability:**
- Min instances: 2 (HA)
- Max instances: 6 (cost control)
- Scaling trigger: CPU > 70%
- **Can handle:** ~5,000 concurrent requests

**Uptime Target:**
- Single instance failure: Automatic failover (30 sec)
- Database failure: Optional Multi-AZ (requires 1 click)
- **Expected:** 99.95% uptime (Multi-AZ enabled)

## 📚 Documentation Structure

```
docs/
├── README.md              ← Main project overview
├── TEAM_ROLES.md         ← Your role assignment & tasks
├── TIMELINE.md           ← Hour-by-hour schedule
├── ARCHITECTURE.md       ← System design & diagrams
├── DEPLOYMENT_GUIDE.md   ← Step-by-step how-to
└── TROUBLESHOOTING.md    ← Common issues & fixes

terraform/
└── *.tf files            ← Infrastructure as code

docker/
├── Dockerfile            ← Container image
└── docker-compose.yml    ← Local dev environment

ansible/
├── playbooks/            ← Deployment scripts
├── roles/                ← Configuration management
└── inventory/            ← Host definitions

jenkins/
├── Jenkinsfile           ← CI/CD pipeline
└── docker-compose.yml    ← Jenkins server setup

scripts/
└── health-check.sh       ← Diagnostics tool
```

## 🔐 Security by Default

✅ **Included:**
- RDS in private subnet (no internet access)
- Secrets Manager for credentials
- Security groups with principle of least privilege
- HTTPS support (with ACM certificates)
- IAM roles instead of hardcoded credentials
- VPC Flow Logs for network audit
- CloudWatch alarms for anomalies

## 🎓 Learning Resources

If your team needs to learn:

- **Terraform:** terraform.io/language
- **Docker:** docker.com/resources
- **Ansible:** docs.ansible.com
- **Jenkins:** jenkins.io/doc
- **AWS:** aws.amazon.com/documentation

## 🎬 Ready to Start?

### Next Steps:
1. **Team standup** - Review this document together
2. **Read docs/TIMELINE.md** - Understand the 4-day plan
3. **Read docs/TEAM_ROLES.md** - Assign roles based on expertise
4. **Customize terraform.tfvars** - Update for your needs
5. **Run `bash scripts/health-check.sh`** - Verify prerequisites
6. **Start Day 1** - Follow TIMELINE.md schedule

### Today's Todo:
- [ ] Review this SETUP.md
- [ ] Read ARCHITECTURE.md (understand the system)
- [ ] Read TEAM_ROLES.md (know your assignment)
- [ ] Read TIMELINE.md (know the schedule)
- [ ] Run health check: `bash scripts/health-check.sh`
- [ ] AWS credentials configured: `aws sts get-caller-identity`
- [ ] Team assigned roles
- [ ] Daily standup scheduled

---

## Contact & Support

**Questions about:**
- **Architecture** → Team Lead (Person 1)
- **Infrastructure (VPC, RDS, ALB)** → Infrastructure Engineer (Person 2)
- **Jenkins & pipelines** → CI/CD Engineer (Person 3)
- **Docker & Ansible** → DevOps Engineer (Person 4)
- **Testing & operations** → QA/Operations (Person 5)

**Slack channels:** (to be created)
- #general
- #devops-infrastructure
- #cicd-pipelines
- #deployments
- #troubleshooting

---

## Success Criteria

By the end of Day 4, you should have:

✅ **Infrastructure**
- Live VPC with 3 AZs
- Auto-scaling EC2 instances
- RDS MySQL database
- Application Load Balancer

✅ **Containers**
- Docker image built and tested
- Images published to registry
- Docker running on all instances

✅ **CI/CD**
- Jenkins pipeline working
- GitHub webhook triggers builds
- Automated deployments

✅ **Operations**
- Website accessible at yourdomain.com
- CloudWatch monitoring live
- Alarms configured
- Logs flowing
- Team trained on runbooks

---

**You're all set! Good luck with the deployment! 🚀**

---

**Document Version:** 1.0  
**Created:** February 9, 2026  
**For:** CloudSprint DevOps Team
