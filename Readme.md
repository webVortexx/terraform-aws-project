# 🚀 Terraform AWS Infrastructure Project

A hands-on Terraform project that provisions a full AWS infrastructure including VPC, Subnet, Internet Gateway, Security Group, and EC2 instance — automated via GitHub Actions.

---

## 📋 Table of Contents

- [Project Overview](#project-overview)
- [Architecture](#architecture)
- [Tech Stack](#tech-stack)
- [Prerequisites](#prerequisites)
- [Project Structure](#project-structure)
- [File Breakdown](#file-breakdown)
- [Setup Guide](#setup-guide)
- [Terraform Commands](#terraform-commands)
- [GitHub Actions CI/CD](#github-actions-cicd)
- [Cost Estimate](#cost-estimate)
- [Lessons Learned](#lessons-learned)
- [Destroy Infrastructure](#destroy-infrastructure)

---

## 📌 Project Overview

This project provisions real AWS infrastructure using **Terraform** (Infrastructure as Code). Instead of clicking through the AWS console, every resource is defined in code, version-controlled in Git, and deployed automatically via a GitHub Actions pipeline.

**What gets created:**
- A custom VPC (Virtual Private Cloud)
- A public subnet inside the VPC
- An Internet Gateway to connect to the internet
- A Route Table with routing rules
- A Security Group (firewall — allows SSH port 22 and HTTP port 80)
- An EC2 instance running Amazon Linux 2023 with Nginx web server

---

## 🏗️ Architecture

```
AWS Cloud (ap-south-1 / Mumbai)
└── VPC (10.0.0.0/16)
    └── Public Subnet (10.0.1.0/24)
        ├── Internet Gateway ──── connects to internet
        ├── Route Table ────────── routes all traffic to IGW
        ├── Security Group ─────── allows port 22 (SSH) + 80 (HTTP)
        └── EC2 Instance ───────── Amazon Linux 2023, t3.micro
                                   runs Nginx web server on boot
```

**GitOps Flow:**
```
Developer (VM)
    │
    │  git push
    ▼
GitHub Repository
    │
    │  triggers automatically
    ▼
GitHub Actions Pipeline
    ├── terraform init
    ├── terraform plan   (on Pull Request)
    └── terraform apply  (on merge to main)
            │
            ▼
        AWS Infrastructure
```

---

## 🛠️ Tech Stack

| Tool | Purpose |
|---|---|
| **Terraform v1.7.5** | Infrastructure as Code |
| **AWS Provider ~> 5.0** | Terraform plugin for AWS |
| **Amazon Linux 2023** | EC2 operating system |
| **Nginx** | Web server on EC2 |
| **GitHub Actions** | CI/CD pipeline |
| **SUSE Linux Enterprise 16** | Local VM where Terraform runs |
| **AWS IAM Role** | Authentication (no hardcoded keys) |

---

## ✅ Prerequisites

- AWS Account (free tier or paid)
- GitHub Account
- Linux VM (any distro)
- Terraform installed (`terraform --version`)
- AWS CLI installed and configured
- SSH key pair generated

### Install Terraform (SUSE/openSUSE)
```bash
curl -fsSL https://releases.hashicorp.com/terraform/1.7.5/terraform_1.7.5_linux_amd64.zip -o terraform.zip
unzip terraform.zip
sudo mv terraform /usr/local/bin/
terraform --version
```

### Install AWS CLI
```bash
curl "https://awscli.amazonaws.com/awscli-exe-linux-x86_64.zip" -o "awscliv2.zip"
unzip awscliv2.zip
sudo ./aws/install
aws --version
```

### Generate SSH Key
```bash
ssh-keygen -t rsa -b 2048 -f ~/.ssh/terraform-key -N ""
```

### AWS Authentication (IAM Role — recommended)
Instead of using access keys, an IAM Role with `AdministratorAccess` is attached directly to the EC2 instance. This is the secure, production-grade approach.

```bash
# Verify role is working
aws sts get-caller-identity
```

---

## 📁 Project Structure

```
terraform-aws-project/
├── main.tf              ← All AWS resources
├── variables.tf         ← Variable declarations
├── outputs.tf           ← Output values shown after apply
├── terraform.tfvars     ← Variable values (not committed to git)
├── .gitignore           ← Excludes state files and secrets
└── .github/
    └── workflows/
        └── terraform.yml  ← GitHub Actions CI/CD pipeline
```

---

## 📄 File Breakdown

### `variables.tf`
Declares all input variables. Think of these as function arguments — they make the config reusable.

```hcl
variable "aws_region"    { default = "ap-south-1" }
variable "project_name"  { default = "myapp" }
variable "vpc_cidr"      { default = "10.0.0.0/16" }
variable "subnet_cidr"   { default = "10.0.1.0/24" }
variable "instance_type" { default = "t3.micro" }
variable "ami_id"        { default = "ami-0c95fa15b20f5400e" }
```

### `main.tf`
The core file. Defines every AWS resource in order:
- `terraform {}` block → declares AWS provider version
- `provider "aws"` → sets the region
- `aws_key_pair` → uploads SSH public key to AWS
- `aws_vpc` → creates private network
- `aws_internet_gateway` → connects VPC to internet
- `aws_subnet` → public subnet inside VPC
- `aws_route_table` → routing rules (send all traffic to IGW)
- `aws_route_table_association` → links route table to subnet
- `aws_security_group` → firewall (allow ports 22 and 80)
- `aws_instance` → EC2 server with Nginx installed via `user_data`

### `outputs.tf`
Prints useful info after `terraform apply`:
```
ec2_public_ip  = "13.235.xx.xx"
ssh_command    = "ssh -i ~/.ssh/terraform-key ec2-user@13.235.xx.xx"
website_url    = "http://13.235.xx.xx"
vpc_id         = "vpc-xxxxxxxxx"
```

### `terraform.tfvars`
Sets explicit values for variables. Not committed to Git (in `.gitignore`) to keep secrets safe.

### `.gitignore`
```
*.tfstate
*.tfstate.backup
.terraform/
.terraform.lock.hcl
*.tfvars
*.pem
*.key
```

---

## 🚀 Setup Guide

### Step 1 — Clone the repo
```bash
git clone https://github.com/YOUR_USERNAME/terraform-aws-project.git
cd terraform-aws-project
```

### Step 2 — Create your tfvars file
```bash
cat > terraform.tfvars <<EOF
aws_region    = "ap-south-1"
project_name  = "myapp"
vpc_cidr      = "10.0.0.0/16"
subnet_cidr   = "10.0.1.0/24"
instance_type = "t3.micro"
ami_id        = "ami-0c95fa15b20f5400e"
EOF
```

### Step 3 — Deploy
```bash
terraform init
terraform validate
terraform plan
terraform apply
```

### Step 4 — Test
```bash
# Get outputs
terraform output

# SSH into EC2
ssh -i ~/.ssh/terraform-key ec2-user@$(terraform output -raw ec2_public_ip)

# Test website
curl http://$(terraform output -raw ec2_public_ip)
```

---

## ⚡ Terraform Commands

| Command | What it does |
|---|---|
| `terraform init` | Downloads provider plugins (run once) |
| `terraform validate` | Checks for syntax errors |
| `terraform plan` | Preview what will be created/changed/destroyed |
| `terraform apply` | Deploy the infrastructure |
| `terraform output` | Show output values |
| `terraform state list` | List all managed resources |
| `terraform destroy` | Delete all created resources |

### How to read `terraform plan` output:
| Symbol | Meaning |
|---|---|
| `+` | Will be **created** |
| `-` | Will be **destroyed** |
| `~` | Will be **modified** |

---

## 🔄 GitHub Actions CI/CD

The pipeline in `.github/workflows/terraform.yml` automates Terraform:

**On Pull Request → runs `terraform plan`**
**On merge to main → runs `terraform apply`**

### Required GitHub Secrets
Go to repo → Settings → Secrets → Actions → add:

| Secret | Value |
|---|---|
| `AWS_ACCESS_KEY_ID` | IAM user access key |
| `AWS_SECRET_ACCESS_KEY` | IAM user secret key |
| `AWS_REGION` | `ap-south-1` |

### GitOps Workflow
```bash
# Make a change
nano main.tf

# Create a branch
git checkout -b add-port-8080

# Push and open a Pull Request
git add .
git commit -m "open port 8080 in security group"
git push origin add-port-8080

# GitHub Actions runs terraform plan automatically on the PR
# Merge PR → GitHub Actions runs terraform apply automatically
```

---

## 💰 Cost Estimate

| Resource | Cost |
|---|---|
| EC2 t3.micro | ~$0.0116/hr |
| VPC | FREE |
| Internet Gateway | FREE |
| Subnet, Route Table, Security Group | FREE |
| Public IP (while running) | ~$0.005/hr |
| **Total per day (8 hrs)** | **~$0.13** |
| **Total per week** | **~$0.90** |

> 💡 Always run `terraform destroy` when done practicing to avoid unnecessary charges.

### Set a billing alert
AWS Console → Billing → Budgets → Create Budget → set alert at $10

---

## 📚 Lessons Learned

### Key Terraform Concepts

**Block format:**
```hcl
resource "RESOURCE_TYPE" "YOUR_NAME" {
  argument = value
}
```

**Referencing resources (how they link together):**
```hcl
subnet_id = aws_subnet.public.id
#           ^resource_type.name.attribute
```

**Variable interpolation in strings:**
```hcl
name = "${var.project_name}-vpc"   # → "myapp-vpc"
```

**The core workflow:**
```
init → validate → plan → apply → destroy
```

### What each resource does

```
VPC              → your private network on AWS
Internet Gateway → connects VPC to the internet
Subnet           → a section of the VPC for your servers
Route Table      → traffic routing rules
Security Group   → firewall (allow/deny ports)
EC2 Instance     → your virtual server
```

### OCI vs AWS — Same Terraform concepts, different provider

```
AWS resource          OCI resource
aws_vpc          →    oci_core_vcn
aws_instance     →    oci_core_instance
aws_s3_bucket    →    oci_objectstorage_bucket
```

### GitOps — Infrastructure as Code in Git

- Store all Terraform code in Git
- Use Pull Requests to review infra changes
- Pipeline auto-applies on merge — no manual `terraform apply`
- Roll back infrastructure by reverting a commit

---

## 🗑️ Destroy Infrastructure

Always destroy when done to avoid charges:

```bash
terraform destroy
# type 'yes' when prompted
```

Verify everything is deleted:
```bash
aws ec2 describe-instances \
  --query "Reservations[*].Instances[*].[InstanceId,State.Name]" \
  --output table \
  --region ap-south-1
```

---

## 👤 Author

Learning Terraform from scratch — from a bare Linux VM to full AWS infrastructure with GitOps pipeline.

**Environment:** SUSE Linux Enterprise Server 16 on AWS EC2  
**Region:** ap-south-1 (Mumbai)  
**Completed:** April 2026
