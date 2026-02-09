# CloudSprint Architecture & Design

## System Overview

CloudSprint deploys a highly available WordPress website on AWS with:
- **Auto-scaling** EC2 instances
- **Load balancing** via Application Load Balancer (ALB)
- **Database** on RDS MySQL (in private subnet)
- **Container orchestration** via Docker
- **Infrastructure as Code** via Terraform
- **Deployment automation** via Ansible + Jenkins

## Physical Architecture

```
┌─────────────────────────────────────────────────────────────┐
│                         Internet                             │
│                    (Users worldwide)                         │
└────────────────────────────┬────────────────────────────────┘
                             │ (HTTPS)
                    ┌────────▼────────┐
                    │  Route53 DNS    │
                    │ (cloudsprint.   │
                    │  example.com)   │
                    └────────┬────────┘
                             │
                    ┌────────▼────────────────────┐
                    │  AWS CloudFront (Optional)   │ CDN
                    │  Static content caching      │
                    └────────┬────────────────────┘
                             │
         ┌───────────────────┴───────────────────┐
         │                                       │
    ┌────▼──────────────────────────────────────▼──────┐
    │         Application Load Balancer (ALB)          │
    │    Public Subnets (AZ-a, AZ-b, AZ-c)            │
    │    Ports: 80 (HTTP), 443 (HTTPS)               │
    │    Target Group: WordPress Containers          │
    │    Health Check: / (HTTP 200)                  │
    └────┬──────────────────────────────────────┬─────┘
         │                                      │
    ┌────┴────────┐                    ┌───────┴──────┐
    │             │                    │              │
┌───▼────┐    ┌──▼────┐            ┌──▼────┐    ┌───▼────┐
│ Private │    │Private│            │Private│    │Private │
│ Subnet │    │Subnet │            │Subnet │    │Subnet  │
│  AZ-a  │    │ AZ-b  │            │ AZ-c  │    │ AZ-d   │
└───┬────┘    └──┬────┘            └──┬────┘    └───┬────┘
    │            │                   │             │
┌───▼──────────────────┐   ┌──────────────────────▼───┐
│  Auto Scaling Group   │   │  NAT Gateways (per AZ)   │
│  (Min: 2, Max: 6)     │   │  Allow outbound internet │
│  Target: 3 instances  │   └──────────┬──────────────┘
│  ┌──────────────────┐ │              │
│  │ EC2: t3.medium   │ │              │
│  │ ┌──────────────┐ │ │              │
│  │ │ Docker       │ │ │              │
│  │ │ ┌──────────┐ │ │ │              │
│  │ │ │WordPress │ │ │ │              │
│  │ │ │Container │ │ │ │              │
│  │ │ └──────────┘ │ │ │              │
│  │ │  Port: 80    │ │ │              │
│  │ └──────────────┘ │ │              │
│  │                  │ │              │
│  │ Runs Instance:   │ │              │
│  │  - Docker       │ │              │
│  │  - CloudWatch   │ │              │
│  │  - Ansible      │ │              │
│  └──────────────────┘ │              │
│                       │              │
└───────────────────────┘              │
                                       │
                        ┌──────────────▼────────────┐
                        │   RDS MySQL Database      │
                        │   (Private Subnet)        │
                        │   Multi-AZ capable        │
                        │   ┌────────────────────┐  │
                        │   │ wordpress database │  │
                        │   │ admin user         │  │
                        │   │ Encrypted storage  │  │
                        │   │ Automated backups  │  │
                        │   └────────────────────┘  │
                        └───────────────────────────┘
```

## Network Architecture

### VPC (10.0.0.0/16)

**Public Subnets** (ALB Tier):
- 10.0.1.0/24 (AZ-a)
- 10.0.2.0/24 (AZ-b)
- 10.0.3.0/24 (AZ-c)
- Routes: 0.0.0.0/0 → Internet Gateway

**Private Subnets** (Application Tier):
- 10.0.4.0/24 (AZ-a)
- 10.0.5.0/24 (AZ-b)
- 10.0.6.0/24 (AZ-c)
- Routes: 0.0.0.0/0 → NAT Gateway (in respective AZ)

**Private Subnets** (Database Tier):
- Managed by RDS subnet group
- No direct internet access

### Security Groups

| Layer | Security Group | Inbound Rules | Outbound |
|-------|---|---|---|
| **ALB** | `cloudsprint-alb-sg` | 80 (HTTP) from 0.0.0.0/0 <br/> 443 (HTTPS) from 0.0.0.0/0 | All (0.0.0.0/0) |
| **EC2** | `cloudsprint-ec2-sg` | 80 (HTTP) from ALB SG <br/> 443 (HTTPS) from ALB SG | All (0.0.0.0/0) |
| **RDS** | `cloudsprint-rds-sg` | 3306 (MySQL) from EC2 SG | All (0.0.0.0/0) |

## CI/CD Pipeline Architecture

```
┌─────────────────────┐
│  Developer commits  │
│   to Git (main)     │
└──────────┬──────────┘
           │
           │ (Webhook)
           │
┌──────────▼──────────────────────────────────────────┐
│             Jenkins Server (EC2)                     │
│  ┌──────────────────────────────────────────────┐  │
│  │ Pipeline Stages:                              │  │
│  │                                               │  │
│  │ 1. Checkout                                   │  │
│  │    └─ Git clone from GitHub                   │  │
│  │                                               │  │
│  │ 2. Build Docker Image                         │  │
│  │    └─ docker build -t cloudsprint:BUILD_ID   │  │
│  │                                               │  │
│  │ 3. Test Docker Image                          │  │
│  │    └─ docker run + health checks             │  │
│  │                                               │  │
│  │ 4. Push to Registry                           │  │
│  │    └─ docker push to Docker Hub              │  │
│  │                                               │  │
│  │ 5. Deploy with Ansible                        │  │
│  │    └─ ansible-playbook site.yml              │  │
│  │       (Pull image, stop old, start new)      │  │
│  │                                               │  │
│  └──────────────────────────────────────────────┘  │
└──────────┬───────────────────────────────────────┘
           │
    ┌──────┴─────────────────────────────────┐
    │                                        │
┌───▼──────────────────────┐   ┌───────────▼──────────┐
│   Auto Scaling Group     │   │  Docker Registry     │
│   (All EC2 instances)    │   │  (Docker Hub / ECR)  │
│                          │   │                      │
│ 1. SSH to each instance  │   │ cloudsprint/         │
│ 2. Run ansible task      │   │ wordpress:BUILD_ID   │
│ 3. Pull new image        │   │                      │
│ 4. Stop old container    │   └──────────────────────┘
│ 5. Start new container   │
│ 6. Health check via ALB  │
│                          │
└──────────────────────────┘
           │
           │ (Zero-downtime deployment)
           │
    ┌──────▼────────────────────────────────┐
    │      Application Load Balancer        │
    │   Routes traffic to healthy targets   │
    │   Health check: Every 30 seconds      │
    │   Deregistration delay: 30 seconds    │
    │                                       │
    └──────────────────────────────────────┘
```

## Data Flow Architecture

### User Request Flow
1. User → CloudFront (optional CDN)
2. CloudFront/User → Route53 DNS
3. DNS → ALB IP
4. ALB → Target Group (healthy EC2 instance)
5. EC2 → Docker Container (WordPress)
6. WordPress Container → RDS MySQL

### Deployment Flow
1. Developer → Git (GitHub)
2. Git Webhook → Jenkins
3. Jenkins → Build Docker image
4. Jenkins → Push to registry
5. Jenkins → Trigger Ansible
6. Ansible → SSH to EC2 instances
7. Ansible → Pull new image from registry
8. Ansible → Stop/start containers
9. Container → RDS (for initialization if needed)
10. ALB → Health check → Redirect traffic

## Scaling Architecture

### Horizontal Scaling (Auto Scaling Group)

**Scaling Metrics:**
- CPU Utilization > 70% → Scale UP
- CPU Utilization < 30% → Scale DOWN

**Scaling Behavior:**
- Cooldown: 300 seconds
- Min Instances: 2 (HA requirement)
- Max Instances: 6 (cost control)
- Desired: 3

**Scale-Up Process:**
1. ASG launches new EC2 instance
2. Instance starts with same AMI
3. Ansible applies configuration
4. Docker pulls latest image
5. Container starts
6. ALB health check pings
7. Instance joins load balancer target group

### Vertical Scaling (Instance Size)

**Instance Type Recommendations:**
- **Dev:** t3.micro (cost-optimized, not for prod)
- **Staging:** t3.small
- **Production:** t3.medium (4 vCPU, 1GB RAM minimum)
- **High Traffic:** t3.large or m5.xlarge

## Database Architecture

### RDS MySQL Configuration
- **Engine:** MySQL 8.0
- **Instance:** db.t3.micro (dev), db.t3.small (staging), db.t3.medium+ (prod)
- **Storage:** 20GB gp3 (general purpose SSD)
- **Backup Retention:** 7 days
- **Backup Window:** 03:00-04:00 UTC
- **Maintenance Window:** Sunday 04:00-05:00 UTC

### Data Protection
- **Encryption:** EBS encryption enabled
- **Secrets:** Database password stored in AWS Secrets Manager
- **Subnet:** Private (no direct internet access)
- **Security Group:** Only allow port 3306 from EC2 SG
- **Multi-AZ:** Optional (enable for production HA)

### Backup Strategy
- **Automated:** Daily snapshots (7 day retention)
- **Manual:** Create snapshot before major changes
- **Recovery:** Point-in-time restore to any second in retention window

## Monitoring & Logging Architecture

### CloudWatch Metrics
- **EC2:** CPU, Memory, Disk, Network
- **RDS:** CPU, Storage, Connections, Query Performance
- **ALB:** Request count, Target response time, HTTP 4xx/5xx errors
- **Application:** Custom metrics via Docker stats

### CloudWatch Logs
- **VPC Flow Logs:** Network traffic analysis
- **RDS Logs:** Slow queries, errors, general log
- **Application Logs:** /var/log/docker.log

### Dashboards
- CloudSprint Main Dashboard
  - ALB health status
  - ASG instance count
  - RDS CPU/Memory
  - Container restart count
  - Error rate

### Alarms
- ALB Unhealthy Hosts >= 1
- RDS CPU > 80%
- RDS Disk Space < 10%
- EC2 CPU > 90%
- Container restarts > 5/hour

## Disaster Recovery Architecture

### RDS Failover
- **Multi-AZ:** Automatic failover (requires DNS update)
- **Backup/Restore:** Manual restore from snapshot

### Instance Failover
- **Load Balancer:** Automatically removes unhealthy instances
- **Auto Scaling:** Launches replacement instances
- **Container Restart:** Docker restart policy = always

### Scenario: Single Instance Failure
1. ALB health check fails → instance marked unhealthy
2. ALB stops routing traffic (30 sec deregistration)
3. ASG detects unhealthy and launches replacement
4. New instance pulls latest code
5. Container starts → ALB performs health check → traffic restored

### Scenario: Database Failure
1. Check RDS status in AWS console
2. If reboot needed: Reboot RDS (brief downtime)
3. If Multi-AZ failover: Automatic (1-2 min downtime)
4. If catastrophic: Restore from snapshot

## Cost Optimization

### Infrastructure Costs
- **EC2:** t3.medium × 3 ≈ $0.10/hour = $70/month
- **RDS:** db.t3.micro ≈ $0.02/hour = $15/month
- **ALB:** ≈ $20/month + processing (≈$0.006/LCU)
- **NAT:** ≈ $45/month + data processing
- **Data Transfer:** ≈ $0.02 per GB out

### Cost Reduction Strategies
1. **Reserved Instances:** 25-75% discount (1-3 year commitment)
2. **Scheduled Scaling:** Scale down at night/weekends
3. **Spot Instances:** 70% discount (use for non-critical load)
4. **RDS:** ≤ 30 min idle → scale down to micro
5. **ALB:** Switch to NLB if websockets needed (cheaper)

## Security Best Practices Implemented

✅ **Network Isolation**
- RDS in private subnet (no direct internet)
- EC2 not exposed directly (behind ALB)
- Security groupsdefault-deny + explicit allow

✅ **Encryption**
- RDS EBS encryption enabled
- HTTPS/TLS for data in transit (optional)
- Secrets Manager for credentials

✅ **Access Control**
- IAM roles for EC2 (no hardcoded credentials)
- EC2 instance profile for Secrets Manager access
- SSH key-based authentication

✅ **Monitoring**
- VPC Flow Logs for network audit
- CloudTrail for API calls
- CloudWatch alarms for anomalies

✅ **Updates & Patching**
- Auto minor version updates enabled (RDS)
- Regular AMI updates recommended
- Docker image security scanning

---

**Document Version:** 1.0  
**Last Updated:** February 9, 2026  
**Diagram Tool:** ASCII/Mermaid
