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