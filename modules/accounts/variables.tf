# ---------------------------------------------------------------------------
# Accounts module variables
# ---------------------------------------------------------------------------

variable "organization_id" {
  description = "AWS Organization ID"
  type        = string
}

variable "core_ou_id" {
  description = "Core OU ID"
  type        = string
}

variable "workload_ou_id" {
  description = "Workload OU ID"
  type        = string
}

variable "sandbox_ou_id" {
  description = "Sandbox OU ID"
  type        = string
}

variable "primary_region" {
  description = "Primary AWS region"
  type        = string
}

variable "logging_account_email" {
  description = "Email for the logging account"
  type        = string
}

variable "security_account_email" {
  description = "Email for the security account"
  type        = string
}

variable "network_account_email" {
  description = "Email for the network account"
  type        = string
}

variable "dev_account_email" {
  description = "Email for the dev account"
  type        = string
}

variable "staging_account_email" {
  description = "Email for the staging account"
  type        = string
}

variable "prod_account_email" {
  description = "Email for the prod account"
  type        = string
}
