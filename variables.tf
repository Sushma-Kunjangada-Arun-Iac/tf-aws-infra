variable "aws_region" {
  description = "AWS region to deploy resources in"
  type        = string
}

variable "name_suffix" {
  description = "Unique suffix"
  type        = string
}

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

variable "environment" {
  description = "Deployment environment name"
  type        = string
}

variable "owner" {
  description = "Owner or creator name"
  type        = string
}

variable "project" {
  description = "Project tag/name"
  type        = string
}

variable "app_name" {
  description = "Application name (must match Packer tag App)"
  type        = string
}

variable "app_port" {
  description = "Port the app listens on"
  type        = number
}

# Optional: pass AMI ID explicitly. If empty, we'll auto-discover by tags.
variable "ami_id" {
  description = "Custom AMI to launch (leave empty to auto-discover latest)"
  type        = string
  default     = ""
}

# Optional: SSH key pair name (needed if you plan to SSH to demo DB rows)
variable "key_name" {
  description = "EC2 key pair name for SSH; leave empty to skip"
  type        = string
  default     = ""
}

variable "dev_account_id" {
  description = "AWS Account ID where the AMI was built (DEV account)"
  type        = string
}

# ---------- DB config for /etc/webapp.env ----------
variable "db_engine" {
  description = "Database engine string (mysql, mariadb, postgres)"
  type        = string
  default     = "mysql"
}

variable "db_port" {
  description = "Database port number"
  type        = number
}

variable "db_name" {
  description = "Database name"
  type        = string
}

variable "db_user" {
  description = "Database username"
  type        = string
}

# Only add this one if you do NOT use random_password.dbpass
variable "db_password" {
  description = "Database password (sensitive)"
  type        = string
  sensitive   = true
}
