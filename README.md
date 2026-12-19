``markdown
# Terraform Practical Task
## Static Website Hosting & Modular Two-Tier VPC Architecture

**Author:** Mahmoud Rabea  
**GitHub:** [mahmoudrabea01](https://github.com/mahmoudrabea01)  
**Repository:** [terraform-practical-task](https://github.com/mahmoudrabea01/terraform-practical-task)  
**Technology:** Terraform, AWS, Infrastructure as Code (IaC)

---

# Table of Contents

1. [Getting Started — Downloading the Project](#1-getting-started--downloading-the-project)
2. [Part 1 — S3 Static Website Hosting](#2-part-1--s3-static-website-hosting)
3. [Part 2 — Modular Two-Tier VPC Architecture](#3-part-2--modular-two-tier-vpc-architecture)
4. [Post-Approval — AWS Deployment, Validation, Cost Optimization and Cleanup](#4-post-approval--aws-deployment-validation-cost-optimization-and-cleanup)

---

# 1. Getting Started — Downloading the Project

## 1.1 Project Overview

This repository contains two independent Terraform projects developed as part of the Route Academy DevOps & Cloud Infrastructure practical task.

The objective is to demonstrate how to provision AWS infrastructure using Terraform and Infrastructure as Code.

The project consists of:

- **Part 1:** Hosting a static website using Amazon S3.
- **Part 2:** Building a modular two-tier network architecture using Amazon VPC, subnets, security groups, and EC2 instances.

Both projects use Terraform to define and manage infrastructure instead of creating resources manually through the AWS Management Console.

## 1.2 Prerequisites

Before working with the project, install the following tools:

| Tool | Purpose |
|---|---|
| Git | Clone and manage the repository |
| Terraform | Define and manage infrastructure |
| AWS CLI | Authenticate and interact with AWS |
| VS Code | Edit Terraform and documentation files |

Official installation resources:

- Terraform: https://developer.hashicorp.com/terraform/install
- AWS CLI: https://docs.aws.amazon.com/cli/latest/userguide/getting-started-install.html
- Git: https://git-scm.com/downloads
- VS Code: https://code.visualstudio.com/

**Important:** An AWS account and valid credentials are not required to read or edit the project. They are required to access AWS resources and perform deployment operations.

## 1.3 Clone the Repository

Open PowerShell or your preferred terminal.

Navigate to the directory where you want to store the project:

```powershell
cd D:\Studying\Projects
```

Clone the repository:

```powershell
git clone https://github.com/mahmoudrabea01/terraform-practical-task.git
```

Navigate into the project:

```powershell
cd terraform-practical-task
```

Open the project in VS Code:

```powershell
code .
```

## 1.4 Download an Existing Repository

If you prefer not to use Git, open the repository:

https://github.com/mahmoudrabea01/terraform-practical-task

Then:

1. Click the green **Code** button.
2. Select **Download ZIP**.
3. Extract the ZIP file.
4. Open the extracted project directory in VS Code.

## 1.5 Pull the Latest Changes

If you have already cloned the repository, use:

```powershell
git pull origin main
```

This retrieves the latest committed changes from the GitHub repository.

If your default branch has a different name, replace `main` with the appropriate branch.

## 1.6 Repository Structure

The overall repository structure is:

```text
terraform-practical-task/
│
├── part-1-s3-static-website/
│   ├── main.tf
│   ├── variables.tf
│   ├── terraform.tfvars
│   ├── outputs.tf
│   └── index.html
│
├── part-2-vpc-architecture/
│   ├── main.tf
│   ├── variables.tf
│   ├── terraform.tfvars
│   ├── outputs.tf
│   │
│   └── modules/
│       └── vpc_stack/
│           ├── main.tf
│           ├── variables.tf
│           └── outputs.tf
│
├── .gitignore
└── README.md
```

Each project has its own Terraform configuration and working directory.

This separation allows us to initialize, validate, plan, deploy, and destroy each infrastructure stack independently.

---

# 2. Part 1 — S3 Static Website Hosting

## 2.1 Objective

The first part of the assignment is to provision a static website using Amazon S3.

The website must:

- Be hosted in an S3 bucket.
- Have a globally unique bucket name.
- Upload a local `index.html` file.
- Enable static website hosting.
- Allow anonymous users to read website objects.
- Provide the website endpoint through a Terraform output.

We use separate Terraform resources for the bucket, website configuration, object upload, public access configuration, and bucket policy.

## 2.2 Architecture Overview

The architecture is straightforward:

```text
                  Internet Users
                        |
                        |
                        v
              S3 Static Website
                   Endpoint
                        |
                        |
                        v
                 S3 Bucket
                        |
             +----------+----------+
             |                     |
             v                     v
          index.html          Bucket Policy
                                   |
                                   v
                              s3:GetObject
                                   |
                                   v
                            Public Read Access
```

Users access the website through the S3 website endpoint.

The bucket policy allows anonymous users to retrieve website objects using `s3:GetObject`.

**Important:** S3 static website endpoints use HTTP, not HTTPS. HTTPS would require an additional service such as CloudFront.

## 2.3 Folder Structure

```text
part-1-s3-static-website/
│
├── main.tf
│
├── variables.tf
│
├── terraform.tfvars
│
├── outputs.tf
│
└── index.html
```

### Explanation of Each File

| File | Responsibility |
|---|---|
| `main.tf` | Defines the Terraform provider and AWS resources |
| `variables.tf` | Defines configurable input variables |
| `terraform.tfvars` | Supplies actual configuration values |
| `outputs.tf` | Exposes the generated website endpoint |
| `index.html` | Contains the website content uploaded to S3 |

## 2.4 What We Built and Why

### A. Terraform and AWS Provider Configuration

In `main.tf`, we defined the Terraform version requirement and AWS provider:

```hcl
terraform {
  required_version = ">= 1.5.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 5.0, < 7.0"
    }
  }
}

provider "aws" {
  region = var.aws_region
}
```

**Why?**

Terraform needs a provider to communicate with AWS.

The provider configuration determines which AWS region Terraform will use.

We use a variable for the region rather than hardcoding it in the provider configuration. This makes the project easier to reuse in different AWS regions.

### B. Input Variables

In `variables.tf`:

```hcl
variable "aws_region" {
  description = "AWS region where resources will be deployed"
  type        = string
}

variable "bucket_name" {
  description = "Globally unique name for the S3 bucket"
  type        = string
}
```

**Why?**

Variables separate configuration from infrastructure implementation.

Instead of changing the Terraform resource definitions whenever we want to use a different region or bucket name, we change the values in `terraform.tfvars`.

### C. Terraform Configuration Values

In `terraform.tfvars`:

```hcl
aws_region  = "me-south-1"
bucket_name = "replace-with-your-globally-unique-bucket-name"
```

**Why Bahrain?**

We selected the Bahrain region (`me-south-1`) as the initial deployment region.

This is an opt-in AWS region, so the administrator must confirm that it is enabled in the deployment account.

**Important:** S3 bucket names are globally unique across AWS accounts. The example name must be replaced with an available name before deployment.

### D. Create the S3 Bucket

In `main.tf`:

```hcl
resource "aws_s3_bucket" "website_bucket" {
  bucket = var.bucket_name
}
```

**What does this do?**

Creates the S3 bucket that will store our website files.

We use the variable `bucket_name` to keep the resource reusable.

### E. Configure Static Website Hosting

```hcl
resource "aws_s3_bucket_website_configuration" "website" {
  bucket = aws_s3_bucket.website_bucket.id

  index_document {
    suffix = "index.html"
  }
}
```

**Why?**

An ordinary S3 bucket stores objects but is not automatically configured as a static website.

This resource enables S3 website hosting and identifies `index.html` as the default page.

### F. Configure Public Access

```hcl
resource "aws_s3_bucket_public_access_block" "website_public_access" {
  bucket = aws_s3_bucket.website_bucket.id

  block_public_acls       = false
  block_public_policy     = false
  ignore_public_acls      = false
  restrict_public_buckets = false
}
```

**Why?**

S3 has public access protection settings.

By default, these settings can prevent public bucket policies from working.

Because this assignment requires anonymous website access, we explicitly configure the bucket-level public access settings to permit the public policy.

**Security consideration:**

This configuration intentionally allows public access. It should only be used for the intended public website bucket.

Account-level Block Public Access settings, organization policies, or service control policies can still prevent public access.

### G. Create the Bucket Policy

```hcl
resource "aws_s3_bucket_policy" "website_policy" {
  bucket = aws_s3_bucket.website_bucket.id

  policy = jsonencode({
    Version = "2012-10-17"

    Statement = [
      {
        Effect    = "Allow"
        Principal = "*"
        Action    = "s3:GetObject"

        Resource = "${aws_s3_bucket.website_bucket.arn}/*"
      }
    ]
  })

  depends_on = [
    aws_s3_bucket_public_access_block.website_public_access
  ]
}
```

**Why?**

The bucket policy defines who can access the objects stored in the bucket.

Let's understand the important elements:

| Element | Meaning |
|---|---|
| `Effect = Allow` | Allows the requested action |
| `Principal = "*"` | Applies to everyone, including anonymous users |
| `Action = s3:GetObject` | Allows reading objects |
| `Resource` | Applies to objects inside our bucket |
| `jsonencode()` | Converts the Terraform expression into valid JSON |
| `depends_on` | Ensures public access settings are applied before the bucket policy |

The `depends_on` argument is important because the public access configuration must be established before Terraform attaches the public bucket policy.

**Why not allow all S3 permissions?**

Because website visitors only need to retrieve files.

They do not need permission to upload, delete, or modify objects.

This follows the principle of least privilege.

### H. Upload the Website

```hcl
resource "aws_s3_object" "website_index" {
  bucket = aws_s3_bucket.website_bucket.id
  key    = "index.html"
  source = "${path.module}/index.html"

  content_type = "text/html"
  etag         = filemd5("${path.module}/index.html")
}
```

**Why?**

This resource uploads our local HTML file to the S3 bucket.

Explanation:

- `bucket`: identifies the destination bucket.
- `key`: determines the object name in S3.
- `source`: identifies the local file.
- `content_type`: tells browsers that the object contains HTML.
- `etag`: helps Terraform detect changes to the local file.

Using `path.module` makes the file path independent of the terminal's current working directory.

### I. Terraform Output

In `outputs.tf`:

```hcl
output "website_endpoint" {
  description = "S3 static website endpoint"
  value       = aws_s3_bucket_website_configuration.website.website_endpoint
}
```

**Why?**

We don't want to manually construct the website URL.

AWS provides the website endpoint, and Terraform exposes it through an output.

After deployment, we can retrieve it using:

```powershell
terraform output website_endpoint
```

The returned URL can then be opened in a browser.

## 2.5 Implementation Workflow

The implementation was completed in the following order:

```text
Start
  |
  v
Create Terraform Project Structure
  |
  v
Configure Terraform and AWS Provider
  |
  v
Define Input Variables
  |
  v
Create terraform.tfvars
  |
  v
Create S3 Bucket
  |
  v
Enable Static Website Hosting
  |
  v
Configure Public Access Settings
  |
  v
Create Public Bucket Policy
  |
  v
Upload index.html
  |
  v
Create Website Endpoint Output
  |
  v
terraform fmt
  |
  v
terraform init
  |
  v
terraform validate
  |
  v
terraform plan
  |
  v
Waiting for AWS Authorization
```

## 2.6 Local Validation

We performed the following commands inside the Part 1 directory.

### Format

```powershell
terraform fmt
```

Formats Terraform files consistently.

### Initialize

```powershell
terraform init
```

Downloads the AWS provider and initializes the Terraform working directory.

### Validate

```powershell
terraform validate
```

Checks the Terraform configuration for syntax and internal consistency.

### Plan

```powershell
terraform plan
```

Attempts to generate an execution plan by comparing the desired infrastructure with the existing AWS infrastructure.

**Current status:** Formatting, initialization, and configuration validation were completed locally. The plan operation was blocked because AWS credentials were unavailable.

No AWS infrastructure has been deployed yet.

---

# 3. Part 2 — Modular Two-Tier VPC Architecture

## 3.1 Objective

The second part of the assignment is to create a custom AWS VPC with a public and private network tier.

The infrastructure must contain:

- One custom VPC.
- One public subnet.
- One private subnet.
- One Internet Gateway.
- Separate public and private route tables.
- Security groups for the public and private tiers.
- Three EC2 instances:
  - Frontend.
  - Backend.
  - Database.
- A dynamically retrieved Ubuntu 22.04 AMI.
- A reusable Terraform module.

The most important objective is to implement the infrastructure using a modular structure rather than placing every resource in one large Terraform file.

## 3.2 Architecture Overview

The intended architecture is:

```text
                         INTERNET
                            |
                            |
                            v
                    Internet Gateway
                            |
                            |
                 +----------+----------+
                 |                     |
                 |       VPC           |
                 |    10.0.0.0/16      |
                 |                     |
                 |                     |
          PUBLIC SUBNET          PRIVATE SUBNET
          10.0.1.0/24             10.0.2.0/24
                 |                     |
                 |                     |
          +------+-----+        +------+------+
          |            |        |             |
          v            v        v             v
       Frontend     Public    Backend      Database
        EC2         Route      EC2           EC2
       Instance     Table      Instance      Instance
          |            |        |             |
          |            |        |             |
          +------------+--------+-------------+
                       |
                 Private VPC Network
```

The public subnet has a route to the Internet Gateway.

The private subnet has only the automatically created local VPC route.

The backend and database instances do not receive public IP addresses.

### Traffic Flow

**Internet to Frontend**

Internet users can reach the frontend through its public IP, subject to the public route table and frontend security group.

**Frontend to Backend**

The frontend communicates with the backend through the private VPC network using port `8080`.

**Frontend to Database**

The frontend can communicate with the database through the private VPC network using PostgreSQL's default port `5432`.

**Private Instances to Internet**

The private subnet has no direct internet route.

We intentionally did not create a NAT Gateway because it is not required by the assignment and can introduce additional costs.

## 3.3 Network Configuration

| Component | CIDR / Configuration |
|---|---|
| VPC | `10.0.0.0/16` |
| Public subnet | `10.0.1.0/24` |
| Private subnet | `10.0.2.0/24` |
| Public default route | `0.0.0.0/0` through IGW |
| Private default route | Not configured |
| Internet Gateway | Attached to the VPC |

### Why use separate subnets?

Subnets divide the VPC into logical network segments.

The public subnet contains resources that need direct internet reachability.

The private subnet contains internal resources that should not be directly reachable from the internet.

This separation improves network organization and security.

## 3.4 Folder Structure

```text
part-2-vpc-architecture/
│
├── main.tf
│
├── variables.tf
│
├── terraform.tfvars
│
├── outputs.tf
│
└── modules/
    │
    └── vpc_stack/
        │
        ├── main.tf
        │
        ├── variables.tf
        │
        └── outputs.tf
```

### Root Module

The root directory is responsible for:

- Configuring Terraform.
- Configuring the AWS provider.
- Defining project-wide variables.
- Supplying environment-specific values.
- Calling the reusable VPC module.
- Exposing the module's outputs.

### Child Module: `vpc_stack`

The child module contains the actual infrastructure implementation.

It is responsible for:

- AMI lookup.
- VPC creation.
- Subnet creation.
- Internet Gateway.
- Route tables and associations.
- Security groups.
- Three EC2 instances.
- Module outputs.

### Why use a module?

Without modules, all resources would be defined in one large configuration.

This becomes difficult to maintain as infrastructure grows.

By using a module, we separate infrastructure implementation from project configuration.

The same module can later be reused for another environment by passing different input values.

For example:

```text
Root Configuration
       |
       v
   vpc_stack
       |
       +---- VPC
       |
       +---- Subnets
       |
       +---- Internet Gateway
       |
       +---- Route Tables
       |
       +---- Security Groups
       |
       +---- EC2 Instances
       |
       +---- Outputs
```

## 3.5 Root Configuration

### A. Terraform and AWS Provider

In the root `main.tf`:

```hcl
terraform {
  required_version = ">= 1.5.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 5.0, < 7.0"
    }
  }
}

provider "aws" {
  region = var.aws_region
}
```

This configures the Terraform version requirement and AWS provider.

The provider is configured in the root module and inherited by the child module.

### B. Root Variables

In the root `variables.tf`:

```hcl
variable "aws_region" {
  description = "AWS region where resources will be deployed"
  type        = string
}

variable "vpc_cidr" {
  description = "CIDR block for the VPC"
  type        = string
}

variable "public_subnet_cidr" {
  description = "CIDR block for the public subnet"
  type        = string
}

variable "private_subnet_cidr" {
  description = "CIDR block for the private subnet"
  type        = string
}

variable "instance_type" {
  description = "EC2 instance type"
  type        = string
}

variable "env_name" {
  description = "Environment name"
  type        = string
}
```

These variables allow us to configure the infrastructure without changing the module implementation.

### C. Environment Configuration

In `terraform.tfvars`:

```hcl
aws_region          = "me-south-1"
vpc_cidr            = "10.0.0.0/16"
public_subnet_cidr  = "10.0.1.0/24"
private_subnet_cidr = "10.0.2.0/24"

instance_type = "t3.micro"
env_name      = "terraform-practical"
```

The values are passed from the root module into the child module.

### D. Calling the Module

In the root `main.tf`:

```hcl
module "vpc_stack" {
  source = "./modules/vpc_stack"

  vpc_cidr            = var.vpc_cidr
  public_subnet_cidr  = var.public_subnet_cidr
  private_subnet_cidr = var.private_subnet_cidr
  instance_type       = var.instance_type
  env_name            = var.env_name
}
```

The `source` argument identifies the local module directory.

The remaining arguments pass the root configuration into the module.

We intentionally do not pass an AMI ID because the module retrieves the latest matching Ubuntu AMI dynamically.

### E. Root Outputs

In the root `outputs.tf`:

```hcl
output "frontend_public_ip" {
  description = "Public IP of the frontend EC2 instance"
  value       = module.vpc_stack.frontend_public_ip
}

output "backend_private_ip" {
  description = "Private IP of the backend EC2 instance"
  value       = module.vpc_stack.backend_private_ip
}

output "database_private_ip" {
  description = "Private IP of the database EC2 instance"
  value       = module.vpc_stack.database_private_ip
}

output "vpc_id" {
  description = "ID of the created VPC"
  value       = module.vpc_stack.vpc_id
}
```

These outputs expose selected information from the child module.

After deployment, we can retrieve the frontend's public IP and the private IP addresses of the backend and database instances.

## 3.6 Child Module Implementation

### A. Module Variables

In `modules/vpc_stack/variables.tf`:

```hcl
variable "vpc_cidr" {
  description = "CIDR block for the VPC"
  type        = string
}

variable "public_subnet_cidr" {
  description = "CIDR block for the public subnet"
  type        = string
}

variable "private_subnet_cidr" {
  description = "CIDR block for the private subnet"
  type        = string
}

variable "instance_type" {
  description = "EC2 instance type"
  type        = string
}

variable "env_name" {
  description = "Environment name used for resource naming"
  type        = string
}
```

These variables are the module's input interface.

We removed the `ami_id` input variable because the AMI is retrieved dynamically inside the module.

### B. Dynamic Ubuntu AMI Lookup

In `modules/vpc_stack/main.tf`:

```hcl
data "aws_ami" "ubuntu" {
  most_recent = true
  owners      = ["099720109477"]

  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd/ubuntu-jammy-22.04-amd64-server-*"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }

  filter {
    name   = "root-device-type"
    values = ["ebs"]
  }
}
```

**Why use a data source?**

Hardcoding an AMI ID is not a good approach because AMI IDs vary between AWS regions.

The data source searches for an Ubuntu 22.04 image published by Canonical and selects the latest matching image.

Our EC2 instances then reference:

```hcl
ami = data.aws_ami.ubuntu.id
```

This makes the infrastructure more portable between supported AWS regions.

### C. Create the VPC

```hcl
resource "aws_vpc" "main" {
  cidr_block           = var.vpc_cidr
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = {
    Name        = "${var.env_name}-vpc"
    Environment = var.env_name
  }
}
```

The VPC provides the isolated virtual network for all our resources.

DNS support and DNS hostnames are enabled to support AWS networking and instance name resolution.

### D. Create the Subnets

Public subnet:

```hcl
resource "aws_subnet" "public" {
  vpc_id                  = aws_vpc.main.id
  cidr_block              = var.public_subnet_cidr
  map_public_ip_on_launch = true

  tags = {
    Name        = "${var.env_name}-public-subnet"
    Environment = var.env_name
    Tier        = "Public"
  }
}
```

Private subnet:

```hcl
resource "aws_subnet" "private" {
  vpc_id     = aws_vpc.main.id
  cidr_block = var.private_subnet_cidr

  tags = {
    Name        = "${var.env_name}-private-subnet"
    Environment = var.env_name
    Tier        = "Private"
  }
}
```

The public subnet automatically assigns public IPv4 addresses to instances launched without an explicit override.

The private subnet does not automatically assign public IP addresses.

A subnet becomes publicly reachable through routing and security configuration, not simply because public IP assignment is enabled.

### E. Create the Internet Gateway

```hcl
resource "aws_internet_gateway" "main" {
  vpc_id = aws_vpc.main.id

  tags = {
    Name        = "${var.env_name}-igw"
    Environment = var.env_name
  }
}
```

The Internet Gateway connects our VPC to the internet.

It is required for the public subnet's internet route.

### F. Create Route Tables

Public route table:

```hcl
resource "aws_route_table" "public" {
  vpc_id = aws_vpc.main.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.main.id
  }

  tags = {
    Name        = "${var.env_name}-public-rt"
    Environment = var.env_name
  }
}
```

Private route table:

```hcl
resource "aws_route_table" "private" {
  vpc_id = aws_vpc.main.id

  tags = {
    Name        = "${var.env_name}-private-rt"
    Environment = var.env_name
  }
}
```

The public route table directs all IPv4 internet traffic through the Internet Gateway.

The private route table has no internet route. AWS automatically creates a local route for communication within the VPC.

### G. Associate Route Tables With Subnets

```hcl
resource "aws_route_table_association" "public" {
  subnet_id      = aws_subnet.public.id
  route_table_id = aws_route_table.public.id
}

resource "aws_route_table_association" "private" {
  subnet_id      = aws_subnet.private.id
  route_table_id = aws_route_table.private.id
}
```

Associations ensure that each subnet uses its intended route table.

### H. Frontend Security Group

```hcl
resource "aws_security_group" "frontend" {
  name        = "${var.env_name}-frontend-sg"
  description = "Security group for public frontend"
  vpc_id      = aws_vpc.main.id

  ingress {
    description = "Allow HTTP traffic"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description = "Allow SSH traffic"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    description = "Allow all outbound traffic"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name        = "${var.env_name}-frontend-sg"
    Environment = var.env_name
  }
}
```

This security group allows:

- HTTP on port 80.
- SSH on port 22.
- Outbound traffic.

**Production security recommendation:** SSH should ideally be restricted to the administrator's trusted public IP instead of being open to the entire internet.

A key pair must also be configured on the frontend EC2 instance before SSH login can be performed.

### I. Private Security Group

```hcl
resource "aws_security_group" "private" {
  name        = "${var.env_name}-private-sg"
  description = "Security group for private backend and database"
  vpc_id      = aws_vpc.main.id

  ingress {
    description     = "Allow backend traffic from frontend"
    from_port       = 8080
    to_port         = 8080
    protocol        = "tcp"
    security_groups = [aws_security_group.frontend.id]
  }

  ingress {
    description     = "Allow PostgreSQL traffic from frontend"
    from_port       = 5432
    to_port         = 5432
    protocol        = "tcp"
    security_groups = [aws_security_group.frontend.id]
  }

  egress {
    description = "Allow all outbound traffic"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name        = "${var.env_name}-private-sg"
    Environment = var.env_name
  }
}
```

The private security group allows traffic on:

| Port | Purpose | Allowed source |
|---|---|---|
| 8080 | Backend application | Frontend security group |
| 5432 | PostgreSQL | Frontend security group |

**Why use a security group reference?**

Instead of allowing a broad CIDR range, we reference the frontend security group ID.

This allows only instances associated with that security group to initiate connections to the permitted private-tier ports.

Both private instances currently share this security group.

For a production architecture, separate backend and database security groups would provide more granular access control.

### J. Frontend EC2 Instance

```hcl
resource "aws_instance" "frontend" {
  ami                         = data.aws_ami.ubuntu.id
  instance_type               = var.instance_type
  subnet_id                   = aws_subnet.public.id
  vpc_security_group_ids      = [aws_security_group.frontend.id]
  associate_public_ip_address = true

  tags = {
    Name        = "${var.env_name}-frontend"
    Environment = var.env_name
    Role        = "Frontend"
  }
}
```

The frontend instance is deployed in the public subnet.

It receives a public IP and uses the frontend security group.

It is the public-facing entry point of our architecture.

### K. Backend EC2 Instance

```hcl
resource "aws_instance" "backend" {
  ami                         = data.aws_ami.ubuntu.id
  instance_type               = var.instance_type
  subnet_id                   = aws_subnet.private.id
  vpc_security_group_ids      = [aws_security_group.private.id]
  associate_public_ip_address = false

  tags = {
    Name        = "${var.env_name}-backend"
    Environment = var.env_name
    Role        = "Backend"
  }
}
```

The backend instance is deployed in the private subnet.

It does not receive a public IP address.

It is intended to receive application traffic from the frontend through port 8080.

### L. Database EC2 Instance

```hcl
resource "aws_instance" "database" {
  ami                         = data.aws_ami.ubuntu.id
  instance_type               = var.instance_type
  subnet_id                   = aws_subnet.private.id
  vpc_security_group_ids      = [aws_security_group.private.id]
  associate_public_ip_address = false

  tags = {
    Name        = "${var.env_name}-database"
    Environment = var.env_name
    Role        = "Database"
  }
}
```

The database instance is also deployed in the private subnet.

It does not receive a public IP address.

It is intended to accept PostgreSQL connections through port 5432 from the frontend security group.

**Scope clarification:** This configuration provisions the database EC2 instance. It does not install or configure PostgreSQL software.

### M. Module Outputs

In `modules/vpc_stack/outputs.tf`:

```hcl
output "frontend_public_ip" {
  description = "Public IP address of the frontend instance"
  value       = aws_instance.frontend.public_ip
}

output "backend_private_ip" {
  description = "Private IP address of the backend instance"
  value       = aws_instance.backend.private_ip
}

output "database_private_ip" {
  description = "Private IP address of the database instance"
  value       = aws_instance.database.private_ip
}

output "vpc_id" {
  description = "ID of the created VPC"
  value       = aws_vpc.main.id
}
```

The module exposes the IP addresses and VPC ID to the root configuration.

The root module then makes these values available through its own outputs.

## 3.7 Implementation Workflow

The complete implementation workflow:

```text
Start
  |
  v
Create Part 2 Folder Structure
  |
  v
Create vpc_stack Module
  |
  v
Define Module Variables
  |
  v
Configure Dynamic Ubuntu AMI Lookup
  |
  v
Create VPC
  |
  v
Create Public and Private Subnets
  |
  v
Create Internet Gateway
  |
  v
Create Public and Private Route Tables
  |
  v
Associate Route Tables With Subnets
  |
  v
Create Frontend Security Group
  |
  v
Create Private Security Group
  |
  v
Create Frontend EC2 Instance
  |
  v
Create Backend EC2 Instance
  |
  v
Create Database EC2 Instance
  |
  v
Create Module Outputs
  |
  v
Define Root Variables
  |
  v
Configure Root main.tf
  |
  v
Call vpc_stack Module
  |
  v
Create Root Outputs
  |
  v
Create terraform.tfvars
  |
  v
terraform fmt -recursive
  |
  v
terraform init
  |
  v
terraform validate
  |
  v
terraform plan
  |
  v
Waiting for AWS Authorization
```

## 3.8 Local Validation

Inside the Part 2 directory:

```powershell
cd part-2-vpc-architecture
```

Format all Terraform files:

```powershell
terraform fmt -recursive
```

Initialize the project:

```powershell
terraform init
```

Validate the configuration:

```powershell
terraform validate
```

Generate an execution plan:

```powershell
terraform plan
```

**Current status:**

The project has been formatted and initialized, and we addressed a missing `ami_id` module argument during validation.

The plan operation reached the AWS provider but failed because no AWS credentials were available.

This is expected because deployment is awaiting the administrator's AWS account and approval.

---

# 4. Post-Approval — AWS Deployment, Validation, Cost Optimization and Cleanup

## 4.1 Current Project Status

At this stage, the Terraform configurations have been written locally.

We have not deployed any infrastructure to AWS.

The reason is that the project is waiting for the cloud administrator/team leader to review and approve the code.

After approval, we will connect Terraform to the authorized AWS account and proceed with deployment.

The following diagram summarizes the remaining process:

```text
                Terraform Code Completed
                          |
                          v
                 Submit to Team Leader
                          |
                          v
                  Code Review / Approval
                          |
                  +-------+-------+
                  |               |
                Reject          Approve
                  |               |
                  v               v
             Fix Issues      Obtain AWS Access
                  |               |
                  |               v
                  |        Configure AWS CLI
                  |               |
                  |               v
                  |        Verify Identity
                  |               |
                  |               v
                  |        terraform init
                  |               |
                  |               v
                  |        terraform validate
                  |               |
                  |               v
                  |        terraform plan
                  |               |
                  |               v
                  |        Review Estimated Changes
                  |               |
                  |               v
                  |        terraform apply
                  |               |
                  |               v
                  |        Verify AWS Resources
                  |               |
                  |               v
                  |        Capture Screenshots
                  |               |
                  |               v
                  |        terraform destroy
                  |               |
                  |               v
                  |        Verify Cleanup
                  |               |
                  +---------------+
                          |
                          v
                    Task Completed
```

## 4.2 Step 1 — Obtain AWS Authorization

After approval, the team leader will provide an authorized way to access the AWS environment.

Preferred options:

1. AWS IAM Identity Center (SSO), if available.
2. An assigned IAM role or temporary credentials.
3. An authorized IAM user profile if the organization explicitly uses that approach.

**Security requirements:**

- Never commit AWS access keys or secret keys to GitHub.
- Never place credentials directly in `.tf` files.
- Never send credentials through the README.
- Use temporary credentials or SSO when available.
- Follow the team's IAM permission policies.

The AWS provider can obtain credentials through the AWS CLI configuration or supported environment variables.

## 4.3 Step 2 — Configure AWS CLI

If the administrator provides an IAM Identity Center configuration, use:

```powershell
aws configure sso
```

Then authenticate:

```powershell
aws sso login --profile terraform-admin
```

If the organization instead provides an authorized IAM access key, configure a named profile:

```powershell
aws configure --profile terraform-admin
```

AWS CLI will request:

- AWS Access Key ID.
- AWS Secret Access Key.
- Default region.
- Default output format.

Use only the authentication method approved by the administrator.

For the SSO approach, Terraform can use the selected profile through:

```powershell
$env:AWS_PROFILE = "terraform-admin"
```

The AWS provider will use the configured profile and its credentials.

If the organization uses a role-assumption workflow or temporary environment credentials, follow that workflow instead.

Official documentation:

- AWS CLI configuration: https://docs.aws.amazon.com/cli/latest/userguide/cli-configure-files.html
- AWS SSO login: https://docs.aws.amazon.com/cli/latest/userguide/cli-configure-sso.html
- Terraform AWS provider authentication: https://registry.terraform.io/providers/hashicorp/aws/latest/docs

## 4.4 Step 3 — Verify AWS Authentication

Before running Terraform, verify the active AWS identity:

```powershell
aws sts get-caller-identity --profile terraform-admin
```

Expected information includes:

- AWS account ID.
- IAM user or assumed role ARN.
- User ID.

Confirm with the team leader that the returned account is the intended deployment account.

If using a profile, ensure Terraform uses the same profile:

```powershell
$env:AWS_PROFILE = "terraform-admin"
```

Also confirm that the selected AWS region is enabled.

Our initial configuration uses:

```hcl
aws_region = "me-south-1"
```

Bahrain is an opt-in AWS region. The administrator must verify that it is enabled and that the required services and instance types are available.

## 4.5 Step 4 — Initialize and Validate Both Projects

Each project is independent, so we initialize them separately.

### Part 1 — S3

```powershell
cd part-1-s3-static-website

terraform init

terraform fmt

terraform validate
```

### Part 2 — VPC

```powershell
cd ../part-2-vpc-architecture

terraform init

terraform fmt -recursive

terraform validate
```

This ensures both Terraform projects are initialized and their configurations are valid before deployment.

## 4.6 Step 5 — Generate and Review Terraform Plans

Before applying anything, generate the execution plans.

### Part 1

```powershell
cd ../part-1-s3-static-website

terraform plan -out=s3.tfplan
```

### Part 2

```powershell
cd ../part-2-vpc-architecture

terraform plan -out=vpc.tfplan
```

The plan files allow us to review the exact infrastructure changes before applying them.

We should verify:

**S3 Plan**

- One S3 bucket.
- One website configuration.
- One public access block configuration.
- One bucket policy.
- One uploaded HTML object.

**VPC Plan**

- One VPC.
- Two subnets.
- One Internet Gateway.
- Two route tables.
- Two route table associations.
- Two security groups.
- Three EC2 instances.
- The expected outputs.

The AMI lookup will also be resolved using the selected AWS region.

**Important:** If Terraform proposes unexpected resources, replacements, or deletions, stop and investigate before applying.

## 4.7 Step 6 — Review Security and Deployment Readiness

Before applying the infrastructure, verify the following.

### S3

- Replace the placeholder bucket name with a globally unique name.
- Confirm that the bucket is intended to be publicly accessible.
- Confirm that account-level public access restrictions do not prevent the website policy.
- Confirm that the correct `index.html` is uploaded.
- Verify that no sensitive files are included in the public bucket.

### VPC

- Confirm the VPC CIDR and subnet CIDRs do not conflict with existing networks.
- Confirm the frontend is the only instance with a public IP.
- Confirm backend and database instances are in the private subnet.
- Confirm the private route table has no internet route.
- Confirm the private security group references the frontend security group.
- Confirm the AMI is the intended Ubuntu 22.04 image.
- Confirm SSH access is restricted to an approved administrator IP where possible.
- Configure an EC2 key pair if SSH access is required.

**Additional consideration:** Our current private security group permits outbound traffic, but the private route table has no internet route. Therefore, the private instances cannot directly reach the public internet through this architecture.

Also, EC2 instances are provisioned without application or database software installation. Those would be separate configuration steps if required.

## 4.8 Step 7 — Deploy Part 1

After reviewing the plan:

```powershell
cd part-1-s3-static-website

terraform apply s3.tfplan
```

After a successful deployment, retrieve the website endpoint:

```powershell
terraform output website_endpoint
```

Open the returned URL in a browser.

### How to verify S3

1. Open the AWS Management Console.
2. Navigate to Amazon S3.
3. Find the created bucket.
4. Confirm that `index.html` exists.
5. Open the bucket's Properties tab.
6. Confirm static website hosting is enabled.
7. Open the website endpoint.
8. Confirm the expected welcome page is displayed.

If the page is inaccessible, investigate:

- Bucket policy.
- Bucket-level Block Public Access.
- Account-level Block Public Access.
- Organization restrictions.
- Website configuration.
- Correct region and endpoint.

## 4.9 Step 8 — Deploy Part 2

After reviewing the VPC plan:

```powershell
cd ../part-2-vpc-architecture

terraform apply vpc.tfplan
```

After successful deployment, retrieve the outputs:

```powershell
terraform output
```

Retrieve individual values when required:

```powershell
terraform output frontend_public_ip

terraform output backend_private_ip

terraform output database_private_ip

terraform output vpc_id
```

### How to Verify the VPC

Open the AWS Management Console.

Navigate to:

**VPC → Your VPCs**

Verify:

- The custom VPC exists.
- Its CIDR is `10.0.0.0/16`.

Navigate to:

**VPC → Subnets**

Verify:

- The public subnet uses `10.0.1.0/24`.
- The private subnet uses `10.0.2.0/24`.

Navigate to:

**VPC → Internet Gateways**

Verify that the Internet Gateway is attached to the VPC.

Navigate to:

**VPC → Route Tables**

Verify:

- The public route table has a default route through the Internet Gateway.
- The private route table has only the local VPC route.

Navigate to:

**EC2 → Instances**

Verify:

| Instance | Subnet | Public IP |
|---|---|---|
| Frontend | Public | Yes |
| Backend | Private | No |
| Database | Private | No |

Also verify the attached security groups and instance states.

### Connectivity Verification

Once the required services are configured:

- Test HTTP access to the frontend.
- Test SSH access using the approved key pair and source IP.
- From the frontend, test connectivity to the backend on port `8080`.
- From the frontend, test connectivity to the database on port `5432`.

For example, from the frontend:

```bash
nc -zv BACKEND_PRIVATE_IP 8080
```

```bash
nc -zv DATABASE_PRIVATE_IP 5432
```

A successful TCP connection confirms network reachability, not that the application or database software is installed and working.

## 4.10 Step 9 — Cost Optimization

One of our main objectives is to use the minimum resources necessary to satisfy the assignment.

The initial configuration already avoids several unnecessary components.

### Resources We Use

| Resource | Quantity | Reason |
|---|---:|---|
| S3 bucket | 1 | Website hosting |
| VPC | 1 | Isolated network |
| Public subnet | 1 | Frontend |
| Private subnet | 1 | Backend and database |
| Internet Gateway | 1 | Public internet connectivity |
| Route tables | 2 | Public/private routing |
| Security groups | 2 | Network access control |
| EC2 instances | 3 | Frontend, backend, database |

### Cost Optimization Decisions

**1. Use Small EC2 Instances**

We initially selected:

```hcl
instance_type = "t3.micro"
```

The administrator should verify whether this instance type is available and appropriate for the assignment.

Free-tier eligibility depends on AWS account eligibility, region, and current pricing terms. Do not assume the instances will be free.

**2. Avoid NAT Gateway**

We do not need a NAT Gateway because the assignment only requires private instances without direct internet access.

A NAT Gateway would add cost and is unnecessary for the current architecture.

**3. Avoid Unnecessary Load Balancers**

The assignment requires only one frontend EC2 instance.

A load balancer would introduce additional cost without satisfying an additional requirement.

**4. Avoid Unnecessary Elastic IP Addresses**

We can initially use the public IPv4 address automatically assigned to the frontend instance.

We do not need a separate Elastic IP unless there is a specific requirement for a stable address.

**5. Keep the Deployment Period Short**

Deploy only when testing is required.

After taking the necessary screenshots and verifying the results, destroy the infrastructure.

**6. Monitor AWS Costs**

Use AWS Billing and Cost Management to monitor usage.

Remember that some resources may incur charges even when not actively used, depending on the service and configuration.

Check current pricing before deployment:

https://aws.amazon.com/pricing/

## 4.11 Step 10 — Capture Deliverables

After successful deployment, collect screenshots for the assignment.

### Part 1 — S3

Capture:

1. S3 bucket in the AWS Console.
2. Uploaded `index.html`.
3. Static website hosting configuration.
4. Website open in the browser.
5. Terraform output showing the website endpoint.

### Part 2 — VPC

Capture:

1. Custom VPC.
2. Public and private subnets.
3. Internet Gateway.
4. Public and private route tables.
5. Security groups and inbound rules.
6. All three EC2 instances.
7. Terraform outputs showing the public and private IP addresses.

Keep screenshots free of access keys, secret keys, session tokens, or other sensitive credentials.

## 4.12 Step 11 — Destroy the Infrastructure

Once the assignment has been demonstrated and the required screenshots have been captured, we should remove the created AWS infrastructure to avoid unnecessary costs.

**Important:** Destroying resources is permanent for the resources being managed. Confirm with the team leader that cleanup is authorized and that no one needs the environment.

### Destroy Part 2 — VPC

First, move into the Part 2 directory:

```powershell
cd part-2-vpc-architecture
```

Run:

```powershell
terraform destroy
```

Review the proposed deletions and confirm when prompted.

This removes the resources managed by the VPC Terraform state, including:

- Frontend EC2.
- Backend EC2.
- Database EC2.
- Security groups.
- Route tables and associations.
- Internet Gateway.
- Subnets.
- VPC.

### Destroy Part 1 — S3

Move into the Part 1 directory:

```powershell
cd ../part-1-s3-static-website
```

Run:

```powershell
terraform destroy
```

Review the plan and confirm.

Terraform should remove:

- Uploaded website object.
- Bucket policy.
- Website configuration.
- Public access block resource.
- S3 bucket.

**Important:** S3 buckets must be empty before deletion. Terraform normally manages the uploaded object through `aws_s3_object`, but if additional objects or versions were uploaded manually, they may prevent bucket deletion.

Do not use `force_destroy = true` without the administrator's approval.

## 4.13 Step 12 — Verify Cleanup

After both destroy operations complete, verify that the infrastructure has been removed.

### AWS Console Checks

**S3**

- Confirm the created bucket no longer exists.

**EC2**

- Confirm the three instances have been terminated.
- Confirm no project-related Elastic IPs or unattached volumes remain.

**VPC**

- Confirm the project VPC no longer exists.
- Confirm its subnets and Internet Gateway have been removed.
- Confirm no project-related security groups or route tables remain.

### Terraform State Check

Inside each project directory:

```powershell
terraform state list
```

After successful destruction, Terraform should report that no managed resources are present in the state.

If any resources remain, investigate them before considering cleanup complete.

Also review AWS Billing and Cost Management for any remaining charges or resources.

**Note:** Destroying the Terraform-managed infrastructure does not automatically remove the Terraform state file, provider cache, or GitHub repository. Those are separate concerns.

## 4.14 Terraform State and GitHub Safety

Terraform maintains a state file to track the relationship between the configuration and deployed resources.

The local state file is generally:

```text
terraform.tfstate
```

It may contain sensitive infrastructure information.

Therefore, it must not be committed to GitHub.

Our `.gitignore` should include:

```gitignore
# Terraform
**/.terraform/*
*.tfstate
*.tfstate.*
*.tfplan
crash.log
override.tf
override.tf.json
*_override.tf
*_override.tf.json

# Local environment configuration
**/terraform.tfvars

# Sensitive files
*.pem
*.key
.env
.env.*

# IDE
.vscode/
.idea/

# OS
.DS_Store
Thumbs.db
```

For the repository, we can provide example configuration files named:

```text
terraform.tfvars.example
```

These contain the required variable names and example values without exposing credentials or deployment-specific secrets.

For a team environment, a remote Terraform backend with encryption, access control, and state locking should be considered before multiple people manage the same infrastructure.

For this practical assignment, we have initially used local Terraform state.

## 4.15 Final Deployment Workflow

The complete process after approval:

```text
             TEAM LEADER APPROVAL
                       |
                       v
              AWS ACCOUNT ACCESS
                       |
                       v
             AWS CLI AUTHENTICATION
                       |
                       v
             VERIFY AWS IDENTITY
                       |
                       v
             VERIFY AWS REGION
                       |
                       v
             TERRAFORM INITIALIZATION
                       |
                       v
             TERRAFORM VALIDATION
                       |
                       v
             TERRAFORM PLAN
                       |
                       v
             REVIEW RESOURCE CHANGES
                       |
                       v
             APPLY PART 1 - S3
                       |
                       v
             VERIFY STATIC WEBSITE
                       |
                       v
             APPLY PART 2 - VPC
                       |
                       v
             VERIFY NETWORKING AND EC2
                       |
                       v
             TEST CONNECTIVITY
                       |
                       v
             CAPTURE SCREENSHOTS
                       |
                       v
             TEAM LEADER VERIFICATION
                       |
                       v
             DESTROY PART 2 - VPC
                       |
                       v
             DESTROY PART 1 - S3
                       |
                       v
             VERIFY AWS CLEANUP
                       |
                       v
             FINAL GITHUB SUBMISSION
```

---

# Project Completion Summary

This project demonstrates the use of Terraform to provision AWS infrastructure through Infrastructure as Code.

The two practical components cover:

**Part 1 — S3 Static Website Hosting**

- AWS provider configuration.
- Input variables.
- S3 bucket creation.
- Static website hosting.
- Public access configuration.
- Bucket policies.
- Object uploads.
- Terraform outputs.

**Part 2 — Modular Two-Tier VPC Architecture**

- Terraform modules.
- Dynamic AMI lookup.
- Custom VPC.
- Public and private subnets.
- Internet Gateway.
- Route tables.
- Security groups.
- Three EC2 instances.
- Module inputs and outputs.
- Root module configuration.

**Deployment status:** Infrastructure code has been developed locally. AWS deployment, live connectivity testing, screenshots, and resource cleanup are pending team leader approval and authorized AWS access.

**Final objective:** Deploy, validate, demonstrate, document, and safely destroy all resources after the assignment has been reviewed.

---

**Author:** Mahmoud Rabea  
**GitHub:** https://github.com/mahmoudrabea01  
**Repository:** https://github.com/mahmoudrabea01/terraform-practical-task
``