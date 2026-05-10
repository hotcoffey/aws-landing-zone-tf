# ---------------------------------------------------------------------------
# Global input variables
# ---------------------------------------------------------------------------

variable "organization_name" {
  description = "Name of the AWS Organization"
  type        = string
  default     = "hotcoffey-org"
}

variable "primary_region" {
  description = "Primary AWS region for resource deployment"
  type        = string
  default     = "us-east-1"
}

variable "allowed_regions" {
  description = "List of AWS regions allowed by SCPs"
  type        = list(string)
  default     = ["us-east-1", "us-east-2", "us-west-1", "us-west-2"]
}

# ---------------------------------------------------------------------------
# Organizational Units
# ---------------------------------------------------------------------------

variable "core_ou_name" {
  description = "Name of the Core OU (logging, security, networking)"
  type        = string
  default     = "Core"
}

variable "workload_ou_name" {
  description = "Name of the Workload OU (dev, staging, prod)"
  type        = string
  default     = "Workload"
}

variable "sandbox_ou_name" {
  description = "Name of the Sandbox OU (experimental accounts)"
  type        = string
  default     = "Sandbox"
}

# ---------------------------------------------------------------------------
# Account emails
# ---------------------------------------------------------------------------

variable "logging_account_email" {
  description = "Email for the centralized logging account"
  type        = string
}

variable "security_account_email" {
  description = "Email for the security tooling account"
  type        = string
}

variable "network_account_email" {
  description = "Email for the network/hub account"
  type        = string
}

variable "dev_account_email" {
  description = "Email for the development workload account"
  type        = string
}

variable "staging_account_email" {
  description = "Email for the staging workload account"
  type        = string
}

variable "prod_account_email" {
  description = "Email for the production workload account"
  type        = string
}

# ---------------------------------------------------------------------------
# Networking
# ---------------------------------------------------------------------------

variable "vpc_cidr" {
  description = "CIDR block for workload VPCs"
  type        = string
  default     = "10.0.0.0/16"
}

variable "transit_gateway_id" {
  description = "ID of the Transit Gateway for hub-and-spoke networking (empty string to create one)"
  type        = string
  default     = ""
}

# ---------------------------------------------------------------------------
# Logging
# ---------------------------------------------------------------------------

variable "log_retention_days" {
  description = "Number of days to retain CloudTrail and Config logs"
  type        = number
  default     = 365
}
