# CloudSprint - Internship Edition 🎓

**Edition:** Learning-Focused (Simplified)  
**Timeline:** 4-7 Days (Flexible Learning Pace)  
**Team Size:** 5 Interns  
**Tech Stack:** Terraform, Jenkins, Ansible, Docker, WordPress on AWS

## 🎯 Project Overview

This is a **simplified DevOps learning project** where your team will deploy WordPress to AWS using modern DevOps practices. You'll learn about Infrastructure as Code, containerization, CI/CD pipelines, and configuration management - all with a learning focus.

**What You'll Build:**
- Auto-scaling WordPress deployment on AWS
- Containerized application using Docker
- Automated deployment with Ansible
- CI/CD pipeline with Jenkins
- Load balancing and monitoring

**What Makes This "Internship Edition":**
- Reduced complexity (2 AZs vs 3, smaller instances)
- Simplified monitoring (Docker health checks instead of advanced CloudWatch)
- Clear learning objectives for each team member
- Step-by-step documentation
- Small team to build collaboration skills

## 🏗️ Simplified Architecture

```
Internet
  ↓
Load Balancer (ALB)
  ↓
Auto-Scaling Group (1-3 instances)
  ├→ Docker Container (WordPress)
  └→ RDS MySQL Database
  
CI/CD: Git → Jenkins → Docker Build → Ansible Deploy
```

Key Components:
- **AWS VPC:** 2 availability zones, 1 NAT gateway (cost-efficient)
- **Compute:** t3.small instances, auto-scaling 1-3
- **Database:** RDS MySQL (single AZ)
- **Networking:** ALB with health checks
- **Automation:** Docker, Ansible, Jenkins
- **Monitoring:** Basic health checks (CloudWatch optional)

## 📁 Project Structure

```
terraform/          - AWS Infrastructure as Code
docker/            - WordPress container images
ansible/           - Deployment & configuration automation
jenkins/           - CI/CD pipeline definitions
wordpress/         - WordPress custom configurations
scripts/           - Helper & deployment scripts
docs/              - Documentation & guides
```

## 👥 Team Roles (5 People)

| Role | Responsibilities |
|------|---|
| **Team Lead / Architect** | AWS design, Terraform main configs, overall coordination |
| **Infrastructure Engineer** | VPC, networking, security, RDS, load balancer |
| **CI/CD Engineer** | Jenkins setup, pipeline configuration, automation |
| **DevOps Engineer** | Ansible, Docker, deployment, monitoring |
| **QA / Operations** | Testing, documentation, troubleshooting |

📋 **See [docs/TEAM_ROLES.md](docs/TEAM_ROLES.md) for detailed task assignments**

## 🚀 Quick Start

### Day 1: Infrastructure
```bash
cd terraform
terraform init
terraform plan
terraform apply
```

### Day 2-3: Containers & CI/CD
```bash
cd docker && docker build -t cloudsprint-wordpress:latest .
cd jenkins && # Configure Jenkins pipelines
```

### Day 4: Deployment
```bash
cd ansible
ansible-playbook playbooks/site.yml
```

## 🔐 Security Best Practices
- ✅ RDS in private subnet
- ✅ Security groups for network isolation
- ✅ SSL/TLS with AWS ACM
- ✅ IAM roles (no hardcoded credentials)
- ✅ Secrets Manager for sensitive data
- ✅ CloudWatch monitoring

## 💰 Cost Optimization
- Auto-scaling based on CPU usage
- Scale down during off-peak hours
- S3 for static assets
- CloudWatch alarms prevent runaway costs

## 📅 4-Day Timeline

**See [docs/TIMELINE.md](docs/TIMELINE.md) for detailed hour-by-hour schedule**

## 📚 Documentation

- [ARCHITECTURE.md](docs/ARCHITECTURE.md) - Detailed system design
- [TEAM_ROLES.md](docs/TEAM_ROLES.md) - Role assignments & tasks
- [DEPLOYMENT_GUIDE.md](docs/DEPLOYMENT_GUIDE.md) - Step-by-step guide
- [TROUBLESHOOTING.md](docs/TROUBLESHOOTING.md) - Common issues

---

**Status:** ✅ Ready for Deployment  
**Version:** 1.0  
**Last Updated:** February 9, 2026
