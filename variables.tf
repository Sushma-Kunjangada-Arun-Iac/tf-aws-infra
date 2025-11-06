# variables.tf
# ---------------- Core ----------------
variable "aws_region" {
  description = "AWS region to deploy resources in"
  type        = string
}

variable "name_suffix" {
  description = "Unique suffix to distinguish resources"
  type        = string
}

variable "environment" {
  description = "Deployment environment name (e.g., dev, demo, prod)"
  type        = string
}

variable "owner" {
  description = "Owner or creator name (for tagging)"
  type        = string
}

variable "project" {
  description = "Project tag/name"
  type        = string
}

# ---------------- Networking ----------------
variable "vpc_cidr" {
  description = "CIDR block for the VPC"
  type        = string
}

variable "public_subnet_cidrs" {
  description = "List of CIDRs for public subnets"
  type        = list(string)
}

variable "private_subnet_cidrs" {
  description = "List of CIDRs for private subnets"
  type        = list(string)
}

# ---------------- App/AMI ----------------
variable "app_name" {
  description = "Application name (must match Packer tag App)"
  type        = string
}

variable "app_port" {
  description = "Port the app listens on"
  type        = number
}

variable "ami_id" {
  description = "Custom AMI to launch (leave empty to auto-discover latest)"
  type        = string
}

variable "key_name" {
  description = "EC2 key pair name for SSH; leave empty to skip"
  type        = string
}

variable "dev_account_id" {
  description = "AWS Account ID where the AMI was built (DEV account)"
  type        = string
}

# ---------------- Database ----------------
variable "db_engine" {
  description = "Database engine string (mysql, mariadb, postgres)"
  type        = string
  default     = "mysql"
}

variable "db_port" {
  description = "Database port number"
  type        = number
}

variable "db_password" {
  description = "Database password (sensitive)"
  type        = string
  sensitive   = true
}

# ============================================================
# EC2 Instance and Launch Template Variables
# ============================================================

variable "instance_type" {
  description = "EC2 instance type for webapp instances"
  type        = string
  default     = "t3.micro"
}
