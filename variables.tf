# ---------------- Core ----------------
variable "aws_region" {
  description = "AWS region to deploy resources in"
  type        = string
}

variable "name_suffix" {
  description = "Unique suffix to distinguish resources (e.g., us-east-002)"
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

# Pass AMI explicitly or auto-discover latest by tags if empty
variable "ami_id" {
  description = "Custom AMI to launch (leave empty to auto-discover latest)"
  type        = string
  default     = ""
}

# Optional: SSH key pair name (needed if you plan to SSH)
variable "key_name" {
  description = "EC2 key pair name for SSH; leave empty to skip"
  type        = string
  default     = ""
}

variable "dev_account_id" {
  description = "AWS Account ID where the AMI was built (DEV account)"
  type        = string
}

# ---------------- Database (for /etc/webapp.env) ----------------
variable "db_engine" {
  description = "Database engine string (mysql, mariadb, postgres)"
  type        = string
  default     = "mysql"
}

variable "db_host" {
  description = "Database endpoint/host (e.g., RDS endpoint)"
  type        = string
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

variable "db_password" {
  description = "Database password (sensitive)"
  type        = string
  sensitive   = true
}

# ---------------- IAM (for images S3 policy attachment) ----------------
variable "ec2_role_name" {
  description = "Existing EC2 IAM role name to attach the images S3 policy to"
  type        = string
}
