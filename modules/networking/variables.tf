# ---------------------------------------------------------------------------
# Networking module variables
# ---------------------------------------------------------------------------

variable "environment" {
  description = "Environment name (dev, staging, prod)"
  type        = string
}

variable "vpc_cidr" {
  description = "CIDR block for the VPC"
  type        = string
}

variable "public_subnet_cidrs" {
  description = "CIDR blocks for public subnets"
  type        = list(string)
  default     = ["10.0.1.0/22", "10.0.5.0/22", "10.0.9.0/22"]
}

variable "private_subnet_cidrs" {
  description = "CIDR blocks for private subnets"
  type        = list(string)
  default     = ["10.0.17.0/22", "10.0.21.0/22", "10.0.25.0/22"]
}

variable "database_subnet_cidrs" {
  description = "CIDR blocks for database subnets"
  type        = list(string)
  default     = ["10.0.33.0/24", "10.0.34.0/24", "10.0.35.0/24"]
}

variable "transit_gateway_id" {
  description = "Transit Gateway ID (empty string to skip)"
  type        = string
  default     = ""
}

variable "logging_bucket_arn" {
  description = "ARN of the centralized logging S3 bucket"
  type        = string
}

variable "primary_region" {
  description = "Primary AWS region"
  type        = string
}

variable "dev_account_id" {
  description = "Dev account ID"
  type        = string
}

variable "staging_account_id" {
  description = "Staging account ID"
  type        = string
}

variable "prod_account_id" {
  description = "Prod account ID"
  type        = string
}

variable "network_account_id" {
  description = "Network account ID"
  type        = string
}
