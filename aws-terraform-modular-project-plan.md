# AWS 3-Tier Greenfield Infrastructure Plan (VPC, EC2, RDS)

## Top-Level Overview
Design and build a production-grade, modular, greenfield AWS Terraform project connecting VPC (public and private subnets), EC2 (Nginx web server), and an RDS PostgreSQL database in private subnets. The codebase follows standard HashiCorp structure with reusable modules, native unit testing (`infra.tftest.hcl`), workspace-aware sizing, strict input validation, short English comments, and comprehensive execution documentation.

---

## Architecture Design

```
+---------------------------------------------------------------------------------+
|                                AWS Cloud (Region)                               |
|                                                                                 |
|  +---------------------------------------------------------------------------+  |
|  | VPC (modules/network)                                                     |  |
|  |  CIDR: e.g. 10.0.0.0/16                                                   |  |
|  |                                                                           |  |
|  |  +-----------------------+     +---------------------------------------+  |  |
|  |  | Public Subnet 1 (AZ-a)|     | Public Subnet 2 (AZ-b)                |  |  |
|  |  | +-------------------+ |     | (Ready for multi-AZ expansion)        |  |  |
|  |  | | EC2 Instance      | |     |                                       |  |  |
|  |  | | (Ubuntu + Nginx)  | |     |                                       |  |  |
|  |  | | modules/compute   | |     |                                       |  |  |
|  |  | +---------+---------+ |     |                                       |  |  |
|  |  +-----------|-----------+     +---------------------------------------+  |  |
|  |              |  Security Group (HTTP:80)                                  |  |
|  |              |  DB access: port 5432 from the web Security Group only     |  |
|  |              v                                                            |  |
|  |  +-----------------------+     +---------------------------------------+  |  |
|  |  | Private Subnet 1 (AZ-a)|    | Private Subnet 2 (AZ-b)               |  |  |
|  |  | RDS PostgreSQL         |    | (DB subnet group spans both AZs)      |  |  |
|  |  | modules/database       |    | No route to the internet              |  |  |
|  |  +-----------------------+     +---------------------------------------+  |  |
|  |                                                                           |  |
|  |  Internet Gateway (IGW) + public route table (public subnets only)        |  |
|  |  Private route table (local VPC route only)                               |  |
|  +---------------------------------------------------------------------------+  |
+---------------------------------------------------------------------------------+
```

---

## Sub-Tasks

### Sub-Task 1: Project Scaffolding & Root Configuration
- **Intent**: Initialize the root Terraform configuration with provider constraints, input variables with validation, workspace-based locals, and root outputs.
- **Expected Outcomes**:
  - `providers.tf`: Terraform configuration, required version constraints (>= 1.7.0), AWS provider (~> 5.0), and commented remote S3 backend block with DynamoDB state locking.
  - `variables.tf`: Defined root input variables with type constraints, complex object types for network/compute/database configs, and custom validation blocks.
  - `locals.tf`: Workspace lookup mapping (e.g. `dev = "t2.micro"`, `prod = "t3.small"`), environment tags merged with common tags (`merge`).
  - `outputs.tf`: Root outputs exposing Public IP, Website URL (`http://<ip>`), VPC ID, private subnet IDs, and the database endpoint.
- **Todo List**:
  - [x] Create `providers.tf` with AWS provider setup and commented S3 backend.
  - [x] Create `variables.tf` with complex object variables and custom validation rules.
  - [x] Create `locals.tf` with workspace sizing lookup and tag merging.
  - [x] Create `outputs.tf` with exposed endpoints and resource identifiers.
- **Relevant Context**: Root level directory, workspace rules, short English comments explaining the configuration.
- **Status**: `[x] done`

---

### Sub-Task 2: Network Module (`modules/network`)
- **Intent**: Provide foundational network isolation with VPC, 2 public and 2 private subnets across availability zones, an Internet Gateway, and separate public and private route tables.
- **Expected Outcomes**:
  - `modules/network/main.tf`: `aws_vpc`, `aws_subnet` public and private (count for 2 AZs), `aws_internet_gateway`, `aws_route_table` public and private, `aws_route_table_association`.
  - `modules/network/variables.tf`: Configurable VPC CIDR, public and private subnet CIDRs, and module tags.
  - `modules/network/outputs.tf`: Outputs for `vpc_id`, `public_subnet_ids`, `private_subnet_ids`, route table IDs, and `igw_id`.
- **Todo List**:
  - [x] Author `modules/network/variables.tf`.
  - [x] Author `modules/network/main.tf` with VPC, public and private subnets, IGW, route tables.
  - [x] Author `modules/network/outputs.tf`.
- **Relevant Context**: `modules/network/`, short English comments explaining VPC routing and subnet isolation.
- **Status**: `[x] done`

---

### Sub-Task 3: Database Module (`modules/database`)
- **Intent**: Provision a private, encrypted RDS PostgreSQL database in the private subnets, reachable only from the web server.
- **Expected Outcomes**:
  - `modules/database/main.tf`: `aws_security_group` (port 5432 from the web Security Group only), `aws_db_subnet_group`, `aws_db_instance` (`publicly_accessible = false`, `storage_encrypted = true`, `manage_master_user_password = true`).
  - `modules/database/variables.tf`: VPC ID, private subnet IDs, allowed Security Group ID, engine version, instance class, storage, and tags.
  - `modules/database/outputs.tf`: `db_endpoint`, `db_name`, `master_user_secret_arn`, `storage_encrypted`, and `publicly_accessible`.
- **Todo List**:
  - [x] Author `modules/database/variables.tf`.
  - [x] Author `modules/database/main.tf` with Security Group, DB subnet group, and RDS instance.
  - [x] Author `modules/database/outputs.tf`.
  - [x] Remove the old `modules/storage` S3 module.
- **Relevant Context**: `modules/database/`, security rules (private network placement, encryption at rest, no hardcoded passwords).
- **Status**: `[x] done`

---

### Sub-Task 4: Compute Module (`modules/compute`)
- **Intent**: Deploy a secure EC2 instance running Ubuntu with automated Nginx web server initialization and dedicated Security Group.
- **Expected Outcomes**:
  - `modules/compute/main.tf`: `aws_security_group` (HTTP 80, egress all), `data.aws_ami` (latest Ubuntu 22.04 LTS), `aws_instance` with `user_data` installing and starting Nginx with a custom welcome page.
  - `modules/compute/variables.tf`: `vpc_id`, `subnet_id`, `instance_type`, `environment`, and tags.
  - `modules/compute/outputs.tf`: `instance_id`, `public_ip`, and `security_group_id`.
- **Todo List**:
  - [x] Author `modules/compute/variables.tf`.
  - [x] Author `modules/compute/main.tf` with Security Group, AMI data source, EC2 instance, and user_data Nginx script.
  - [x] Author `modules/compute/outputs.tf`.
- **Relevant Context**: `modules/compute/`, cloud-init / user_data automation.
- **Status**: `[x] done`

---

### Sub-Task 5: Root Orchestration & Migration Block (`main.tf`)
- **Intent**: Wire all three modules together in root `main.tf`, pass necessary dependencies, and include commented `import` and `moved` blocks for refactoring demonstration.
- **Expected Outcomes**:
  - `main.tf`: Instantiation of `module.network`, `module.compute`, and `module.database`.
  - Commented examples of `moved` block and `import` block with short English explanations of state migration.
- **Todo List**:
  - [x] Author root `main.tf` connecting network, compute, and database.
  - [x] Include documented `moved` and `import` syntax examples with short English guidance.
- **Relevant Context**: `main.tf`, module referencing.
- **Status**: `[x] done`

---

### Sub-Task 6: Automated Testing (`tests/infra.tftest.hcl`)
- **Intent**: Write native Terraform test suites using `terraform test` syntax and `mock_provider` to validate network CIDRs, private subnets, database privacy and encryption, and compute outputs without AWS credentials.
- **Expected Outcomes**:
  - `tests/infra.tftest.hcl`: Test run blocks validating VPC CIDR match, 2 public and 2 private subnets, no public IPs on private subnets, a private encrypted database, rejection of fewer than 2 private subnets, and the website URL output.
- **Todo List**:
  - [x] Author `tests/infra.tftest.hcl` with validation assertions.
- **Relevant Context**: `tests/`, Terraform 1.7+ test framework (needed for `mock_provider`).
- **Status**: `[x] done`

---

### Sub-Task 7: Documentation & Presentation Guide (`README.md` & PPTX)
- **Intent**: Produce a comprehensive execution manual and presentation deck explaining architecture, module breakdown, execution steps, workspace handling, testing, and teardown.
- **Expected Outcomes**:
  - `README.md`: English step-by-step execution guide (prerequisites, `terraform init`, `validate`, `plan`, `apply`, `test`, `destroy`), architecture breakdown, and troubleshooting tips.
  - `presentation.pptx` (or generated presentation artifact): Slide deck summarizing the architecture, modules, security considerations, and lifecycle.
- **Todo List**:
  - [x] Author detailed `README.md` in English with command snippets.
  - [x] Generate `presentation.pptx` using Office tools covering project architecture and workflow.
- **Relevant Context**: Root documentation and Office generation tools.
- **Status**: `[x] done`
