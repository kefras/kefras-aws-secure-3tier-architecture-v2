# High-Availability 3-Tier AWS Architecture & Disaster Recovery Simulation

A production-ready, secure, and resilient 3-tier cloud application environment provisioned entirely via Infrastructure as Code (Terraform). This project models a secure web layout and documents active live-chaos testing to measure business continuity metrics.


## 🏗️ Architecture & System Design

<p align="center">
  <img src="week 10 architectural diagram.png" alt="Architectural Diagram" width="650">
</p>

## 🏗️ Architectural Blueprint

* **Networking Tier:** Custom VPC deployed across multiple Availability Zones (`us-east-1a` and `us-east-1b`) featuring isolated public web subnets and restricted private database subnets.
* **Compute Tier:** Containerized application tasks managed via Amazon ECS (Elastic Container Service) running behind an Application Load Balancer (ALB).
* **Data Tier:** Fully isolated Amazon RDS PostgreSQL engine protected by standard security groups.
* **Security & Recovery:** Comprehensive perimeters including AWS WAF basic rule blocks, KMS encrypted storage, and automated backup schedules via AWS Backup vaults.

## 🧪 Disaster Recovery Testing & Proven Metrics

Disaster Recovery simulations were performed live in the sandbox environment to calculate real-world recovery targets under failure scenarios:

* **Compute Tier RTO:** **1 Minute, 45 Seconds**
  * *Simulation:* Terminated container instances running in `us-east-1a`. The ALB instantly redirected traffic to healthy pools in `us-east-1b` with zero end-user downtime while the ECS scheduler automatically recycled a new replacement task.
* **Data Tier RTO:** **12 Minutes, 4 Seconds**
  * *Simulation:* Executed a cold-start recovery plan using recovery points inside our encrypted AWS Backup Vault to provision a restored standalone database instance.

## 📂 Repository Structure

* `main.tf` — Core infrastructure layout blueprint (VPC, ECS, ALB, RDS, WAF).
* `backup.tf` — Retention windows, KMS keys, and AWS Backup Vault configurations.
* `docs/runbooks/` — Step-by-step standard operating procedures for recovery engineers.
* `docs/dr-test-report.md` — Full breakdown of system constraints and architectural remediation roadmaps.
