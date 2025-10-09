# Terraform AWS Infrastructure Setup

This repository contains Terraform configuration files for setting up basic AWS networking components as part of the CSYE6225 course. The setup includes a custom VPC, public and private subnets, an internet gateway, and route tables for both public and private networks.

---

## Infrastructure Overview
The Terraform configuration creates the following resources:

- **VPC** – a new virtual private cloud for application deployment  
- **Subnets** – three public and three private subnets in different availability zones  
- **Internet Gateway** – allows internet access for public subnets  
- **Route Tables** – separate public and private route tables with the correct associations  
- **Tags** – every resource includes project, owner, and environment tags for easy identification  

All resource names include a unique suffix (for example, `sushma-demo-001`) to support multiple deployments in the same AWS account.

---

## Prerequisites
Before running any Terraform commands, make sure you have:

- **Terraform** version `1.13.3` or later  
- **AWS CLI** installed and configured  
- Two AWS CLI profiles set up:
  - `dev` – for validation and local checks  
  - `demo` – for creating infrastructure in the demo account  

You can verify profiles using:
aws configure list-profiles

## Commands
1. # Format and Validate (Local)
These commands check the configuration format and syntax before deployment:

terraform fmt -recursive
AWS_PROFILE=dev terraform init
AWS_PROFILE=dev terraform validate
AWS_PROFILE=dev terraform plan

2. # Plan Infrastructure (Preview)
Generate a plan to review what Terraform will create:

AWS_PROFILE=demo terraform plan

3. # Apply Infrastructure (Create Resources)
Deploy the networking setup to the demo AWS account:

AWS_PROFILE=demo terraform apply

4. # Destroy Infrastructure (Clean Up)
Remove all created AWS resources:

AWS_PROFILE=demo terraform destroy

## Continuous Integration (CI)
This repository includes a GitHub Actions workflow (.github/workflows/terraform-ci.yml) that runs automatically on every pull request.
The workflow performs:

terraform fmt -check -recursive

terraform validate

A pull request can be merged only when both checks pass successfully. Branch protection rules are enabled to enforce these checks.

## Repository Structure

Copy code
├── main.tf
├── variables.tf
├── outputs.tf
├── terraform.tfvars
├── versions.tf
├── .github/
│   └── workflows/
│       └── terraform-ci.yml
└── README.md