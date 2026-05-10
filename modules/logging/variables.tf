# ---------------------------------------------------------------------------
# Logging module variables
# ---------------------------------------------------------------------------

variable "organization_name" {
  description = "Name of the AWS Organization"
  type        = string
}

variable "primary_region" {
  description = "Primary AWS region"
  type        = string
}

variable "logging_account_id" {
  description = "Logging account ID"
  type        = string
}

variable "organization_id" {
  description = "AWS Organization ID"
  type        = string
}

variable "log_retention_days" {
  description = "Number of days to retain logs"
  type        = number
  default     = 365
}
