# Cloud Infrastructure Project Guide with Terraform
### AWS Modular Infrastructure: VPC + EC2 (Nginx) + RDS PostgreSQL (100% Greenfield)

---

## 📌 Project Overview

This project is a complete, clean, from-scratch cloud infrastructure (**100% Greenfield**) on **AWS**. It follows engineering best practices for reuse and separation of concerns through **Terraform Modules**.

The project connects three core AWS services:
1. **Network Layer:** A dedicated **VPC**, two **Public Subnets** and two **Private Subnets** spread across two availability zones (**Multi-AZ**), an internet gateway (**IGW**), and separate public and private **Route Tables**. The private route table has no route to the internet.
2. **Compute Layer:** An **EC2** server running **Ubuntu 22.04 LTS** in a public subnet, with **Nginx** installed and started automatically through `user_data`, protected by a dedicated **Security Group** for the web port (80).
3. **Database Layer:** An **RDS PostgreSQL** database in the private subnets, with encryption at rest, no public access, and a master password generated and stored in **AWS Secrets Manager**. Its **Security Group** accepts connections only from the web server's Security Group.

```text
Internet ──► IGW ──► Public subnets:  EC2 (Nginx)
                                          │  port 5432 (only from the web Security Group)
                                          ▼
                     Private subnets: RDS PostgreSQL (not reachable from the internet)
```

---

## 📂 Directory Structure

```text
.
├── modules/
│   ├── network/             # Module 1: VPC, Public + Private Subnets, IGW, Route Tables
│   │   ├── main.tf
│   │   ├── variables.tf
│   │   └── outputs.tf
│   ├── compute/             # Module 2: Security Group + Ubuntu EC2 + Nginx Web Server
│   │   ├── main.tf
│   │   ├── variables.tf
│   │   └── outputs.tf
│   └── database/            # Module 3: RDS PostgreSQL + DB Subnet Group + Security Group
│       ├── main.tf
│       ├── variables.tf
│       └── outputs.tf
├── tests/
│   └── infra.tftest.hcl     # Terraform built-in automated tests (mocked AWS, no credentials)
├── providers.tf             # AWS provider, Terraform versions, Remote S3 Backend example
├── variables.tf             # Root variables with advanced validation rules
├── locals.tf                # Instance size per Workspace and merged resource tags
├── main.tf                  # Main wiring between modules, plus moved and import block examples
├── outputs.tf               # Root outputs (public IP, website URL, VPC ID, DB endpoint)
├── presentation.pptx        # Full project presentation and architecture diagram
└── README.md                # Full manual execution guide
```

---

## 🛠️ Prerequisites

Before running the project against a real AWS account, make sure these tools are available on your machine:

1. **Terraform CLI**: version `1.7.0` or newer.
2. **AWS CLI**: version `2.x`, logged in with an account that can manage VPC, EC2, RDS and Secrets Manager resources.
   ```bash
   aws configure
   ```
3. Verify that you are logged in:
   ```bash
   aws sts get-caller-identity
   ```

---

## 🚀 Step-by-Step Execution Guide

### Step 1: Initialize Terraform
Download the providers and register the local modules:
```bash
terraform init
```

### Step 2: Format and Validate
Make sure the syntax is correct and the configuration has no errors:
```bash
terraform fmt -recursive
terraform validate
```

### Step 3: Run the Native Automated Tests
Check the network, private subnets, database and output requirements programmatically (AWS is mocked, so no credentials are needed):
```bash
terraform test
```

### Step 4: Review the Plan
Generate a plan that shows the resources that will be created in AWS:
```bash
terraform plan
```

### Step 5: Apply and Deploy
Build the actual resources on your AWS account:
```bash
terraform apply -auto-approve
```

> **Cost note:** The RDS instance (`db.t3.micro`) is billed per hour and can take several minutes to create. It is not free outside the AWS free tier, so run `terraform destroy` as soon as you finish testing.

---

## 🌐 Verify the Live Website

When `apply` finishes successfully, the following outputs appear in the terminal:
- `website_url`: direct link to the Nginx server in a browser (example: `http://34.201.50.12`).
- `ec2_public_ip`: the public IP address of the server.
- `vpc_id`: the unique ID of the VPC.
- `private_subnet_ids`: the IDs of the private subnets that hold the database.
- `db_endpoint`: the private database endpoint (reachable only from inside the VPC).
- `db_name`: the name of the initial database.
- `db_master_user_secret_arn`: the Secrets Manager secret that holds the database master password.

Copy the link shown in `website_url` and open it in any web browser. You will see the custom landing page, which confirms the server is running and the whole infrastructure is connected.

### Reading the database password
The password is never stored in the code or in the Terraform files. Read it from Secrets Manager when needed:
```bash
aws secretsmanager get-secret-value --secret-id <db_master_user_secret_arn> --query SecretString --output text
```

---

## 🔀 Managing Multiple Environments (Terraform Workspaces)

The project changes the server size automatically based on the active Workspace, through `locals.tf`:
- `dev` or `default` → `t2.micro` (cost saving)
- `staging` → `t3.small`
- `prod` → `t3.medium`

To create and use a new environment:
```bash
# Create a production environment
terraform workspace new prod

# Switch between environments
terraform workspace select dev

# Show the current environment
terraform workspace show
```

---

## 🧹 Cleanup and Teardown to Avoid Costs

After you finish testing the project, destroy all cloud resources right away to avoid using up your account credit:

```bash
terraform destroy -auto-approve
```

---

## 🔒 Security and Best Practices Applied

- **Database in private subnets**: the RDS instance has `publicly_accessible = false` and sits in subnets with no route to the internet gateway.
- **Least-privilege database access**: the database Security Group accepts port `5432` only from the web server's Security Group, never from `0.0.0.0/0`.
- **Encryption at rest**: RDS `storage_encrypted = true` is enabled.
- **No hardcoded passwords**: `manage_master_user_password = true` lets AWS generate the password and keep it in Secrets Manager.
- **Server port hardening**: the web security group opens only port `80` for valid traffic and isolates all other ports.
- **No secrets or access keys stored**: relies fully on authenticated, temporary AWS CLI / IAM permissions, with no keys embedded in the code.

### Known demo trade-offs
- The web server is still in a public subnet so the Nginx page is reachable from a browser. A production setup would move it to a private subnet behind a load balancer, with a NAT gateway for outbound traffic.
- The database uses `skip_final_snapshot = true` and `deletion_protection = false` so `terraform destroy` works cleanly. Change both for real data.
