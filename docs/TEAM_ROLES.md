# CloudSprint Team Roles - Internship Edition

## Simplified 5-Person Team Structure

This simplified edition focuses on learning key DevOps concepts without overwhelming complexity.

### 1. **Project Lead** (Person 1)
**Focus:** Coordination, AWS setup, decision-making

**Main Responsibilities:**
- [ ] AWS account setup and credential configuration
- [ ] Overall project coordination and daily standups
- [ ] Check on all team members' progress
- [ ] Escalate blockers to mentor

**Core Tasks (Simple):**
- Day 1: AWS account ready, Terraform initialized
- Day 2-3: Oversee Docker and Jenkins setup
- Day 4: Coordinate final deployment

**Learning Goals:**
- Understand AWS account structure
- Learn how Docker, Terraform, and Ansible work together
- Practice project coordination

---

### 2. **Infrastructure Engineer** (Person 2)
**Focus:** AWS networking, security, database

**Main Responsibilities:**
- [ ] Create VPC with 2 AZs (simplified from 3)
- [ ] Setup security groups (ALB, EC2, RDS)
- [ ] Configure RDS MySQL database
- [ ] Verify ALB health checks

**Core Tasks (Simplified):**
- Day 1: VPC and security groups created
- Day 2: RDS database working
- Day 3-4: Load balancer routing traffic

**Files to Work On:**
- terraform/vpc.tf
- terraform/security_groups.tf
- terraform/rds.tf
- terraform/load_balancer.tf

**Learning Goals:**
- Understand VPC, subnets, and security groups
- Learn how databases connect to applications
- Understand load balancing basics

---

### 3. **CI/CD Engineer** (Person 3)
**Focus:** Jenkins setup, pipeline building

**Main Responsibilities:**
- [ ] Jenkins server setup
- [ ] Create pipeline stages
- [ ] Connect to GitHub repository
- [ ] Test Docker image builds

**Core Tasks (Simplified):**
- Day 1-2: Jenkins running
- Day 3: Pipeline building Docker images
- Day 4: Pipeline pushing to registry

**Files to Work On:**
- jenkins/Jenkinsfile
- jenkins/docker-compose.yml

**Learning Goals:**
- Understand CI/CD fundamentals
- Learn Jenkins pipeline structure
- Understand automated testing

---

### 4. **DevOps Engineer** (Person 4)
**Focus:** Docker containers, Ansible automation

**Main Responsibilities:**
- [ ] Docker image optimization
- [ ] Ansible playbook testing
- [ ] Container health checks
- [ ] Deployment automation

**Core Tasks (Simplified):**
- Day 1-2: Docker Dockerfile works
- Day 2-3: Ansible playbooks tested
- Day 4: Full automated deployment

**Files to Work On:**
- docker/Dockerfile
- docker/docker-compose.yml
- ansible/playbooks/site.yml
- ansible/roles/*/tasks/main.yml

**Learning Goals:**
- Understand containerization
- Learn configuration management
- Understand infrastructure automation

---

### 5. **QA/Operations** (Person 5)
**Focus:** Testing, documentation, troubleshooting

**Main Responsibilities:**
- [ ] Test each component as built
- [ ] Document any issues found
- [ ] Verify health checks work
- [ ] Check CloudWatch monitoring

**Core Tasks (Simplified):**
- Days 1-4: Test components continuously
- Document what works and what doesn't
- Help others troubleshoot issues

**Files to Work On:**
- TROUBLESHOOTING.md (update with findings)
- Test scripts
- Documentation updates

**Learning Goals:**
- Understand DevOps testing
- Learn troubleshooting methodology
- Document your learning

---

## Daily Standup (15 minutes)

Each day, answer 3 questions:
1. **What did I complete yesterday?**
2. **What will I do today?**
3. **What's blocking me?**

Keep it short and specific.

---

## Communication & Help

- **Blocker?** Tell the Project Lead immediately
- **Question?** Ask the mentor or your teammates
- **Git error?** Don't panic - slack the team
- **AWS error?** Document the error code, share with team

---

## Success Criteria

**By End of Project:**
- ✅ WordPress accessible via ALB load balancer
- ✅ Database working and connected
- ✅ Jenkins pipeline building and deploying
- ✅ Ansible playbooks working
- ✅ All team members understand what they built

**Celebration:** If all criteria met, you've successfully completed an internship DevOps project!

