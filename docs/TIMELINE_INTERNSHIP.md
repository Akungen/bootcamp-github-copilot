# CloudSprint Timeline - Internship Edition

## Flexible 4-7 Day Learning Schedule

**Goal:** Deploy WordPress to AWS while learning DevOps fundamentals

**Pacing Notes:**
- This is learning-focused, not a race
- Adjust timeline based on team progress
- Some days might take longer - that's OK
- Focus on understanding, not just completing

---

## DAY 1: AWS & Infrastructure Setup

**Daily Goal:** Have AWS infrastructure running

**Morning (Person 1 & 2):**
- [ ] AWS account created and login working
- [ ] VPC created with 2 subnets
- [ ] Security groups created
- [ ] Terraform initialized

**Afternoon (All Team):**
- [ ] Run `terraform apply` (watch it build!)
- [ ] Verify EC2 instances are running
- [ ] Check RDS database is reachable
- [ ] Load Balancer shows healthy targets

**By EOD:**
- ✅ AWS infrastructure running
- ✅ Terraform state created
- ✅ Team understands networking

**If Running Late:** No problem - complete by morning Day 2

---

## DAY 2: Containers & Local Testing

**Daily Goal:** Docker container building and pushing

**Morning (Person 4 & 3):**
- [ ] Docker image builds successfully
- [ ] Image runs locally with docker-compose
- [ ] Health checks working
- [ ] Jenkins starts up

**Afternoon (All Team):**
- [ ] Jenkins can access GitHub
- [ ] Jenkinsfile understood by team
- [ ] First Docker build via Jenkins
- [ ] Image pushed to Docker Hub/Registry

**By EOD:**
- ✅ Docker building automatically
- ✅ Jenkins pipeline partially working
- ✅ Container images in registry

**If Running Late:** Day 3 is all about Ansible anyway

---

## DAY 3: Ansible Automation

**Daily Goal:** Automation on real instances

**Morning (Person 4 & 5):**
- [ ] Ansible can ssh to instances
- [ ] Docker role working (installs Docker)
- [ ] WordPress role partially working
- [ ] Basic health check working

**Afternoon (All Team):**
- [ ] Full Ansible playbook runs successfully
- [ ] Container starts on all instances
- [ ] WordPress database connected
- [ ] ALB showing healthy targets

**By EOD:**
- ✅ Ansible deployments automated
- ✅ WordPress containers running
- ✅ Database communication working

**If Running Late:** Day 4 will be troubleshooting - that's normal!

---

## DAY 4: Full CI/CD & Testing

**Daily Goal:** Everything automated end-to-end

**Morning (All Team):**
- [ ] Git commit triggers Jenkins build
- [ ] Jenkins builds Docker image
- [ ] Jenkins pushes to registry
- [ ] Jenkins triggers Ansible deploy

**Afternoon (All Team):**
- [ ] Verify WordPress is live
- [ ] Test ALB is routing traffic
- [ ] Check health checks
- [ ] Document what you built

**By EOD:**
- ✅ Full CI/CD working (commit → live)
- ✅ WordPress accessible
- ✅ Team understands the whole system

**Extend to Day 5-7 if needed:**
- Fine-tune auto-scaling
- Add more monitoring
- Performance testing
- Advanced Ansible features

---

## Daily Standup (15 minutes)

**Every morning at 10:00 AM**

Each person answers:
1. **What did I accomplish yesterday?**
2. **What's my focus today?**
3. **Am I blocked? Need help?**

Keep it short. Help your teammates.

---

## Key Dependencies

**Must be done before next step:**
1. Terraform → Everything depends on this
2. Docker image building → Needed for Ansible
3. Ansible on instances → Needed for deployment
4. Jenkins pipeline → Needs Ansible working

**Can be done in parallel:**
- Person 1 (Terraform) & Person 3 (Jenkins setup) on Day 1
- Person 4 (Docker) & Person 3 (Jenkins config) on Day 2
- Person 5 (Testing) can start Day 2

---

## Success Checklist

**By End of Project (any day):**
- [ ] WordPress accessible via ALB URL
- [ ] Database connected and working
- [ ] Jenkins builds when you commit
- [ ] Ansible deploys automatically
- [ ] All team members understand the system
- [ ] Instances are healthy (ALB shows green)

---

## Troubleshooting Timeline

**If stuck on Day 1:**
- AWS credentials wrong? Tell Person 1
- Terraform error? Check TROUBLESHOOTING.md
- Can't see instances? Check security groups

**If stuck on Day 2:**
- Docker build fails? Check Dockerfile syntax
- Jenkins won't start? Check logs via docker-compose logs jenkins
- Registry login failing? Check credentials

**If stuck on Day 3:**
- SSH connection denied? Check security groups
- Ansible can't connect? Check instance IP in inventory
- Container won't start? Check docker logs <container>

**If stuck on Day 4:**
- Jenkins not triggering Ansible? Check webhook
- WordPress not showing up? Check ALB target health
- Database connection failing? Check security groups

**Always:** Ask the team first, then check TROUBLESHOOTING.md, then ask mentor

---

## Flexible Timing

**This is NOT a strict schedule.**

- Some things will take longer than expected - that's learning
- Some teams will go faster - that's great
- Extending to 5-7 days is fine
- The goal is understanding, not speed

**When to ask for help:**
- Stuck for 30+ minutes on something?
- Tell your team
- Ask Person 1 (Team Lead)
- Review TROUBLESHOOTING.md

**When you're done early:**
- Help teammates
- Read the docs more deeply
- Add extra features (auto-scaling testing, advanced monitoring)
- Mentor someone else

---

## What You'll Learn

**By end of this project, you'll understand:**

- ✅ How to use Terraform for infrastructure
- ✅ How Docker containers work
- ✅ How to write Ansible playbooks
- ✅ How CI/CD pipelines work
- ✅ How load balancers distribute traffic
- ✅ How to set up Jenkins
- ✅ How databases connect to applications
- ✅ Basic AWS services (VPC, EC2, RDS, ALB)
- ✅ How to troubleshoot DevOps problems
- ✅ How to work in a technical team

---

**Remember:** This is YOUR learning experience. Take your time, ask questions, help teammates, and have fun building something real! 🚀
