# ---------------------------------------------------------------------------
# Security module variables
# ---------------------------------------------------------------------------

variable "organization_name" {
  description = "Name of the AWS Organization"
  type        = string
}

variable "primary_region" {
  description = "Primary AWS region"
  type        = string
}

variable "logging_bucket_arn" {
  description = "ARN of the centralized logging S3 bucket"
  type        = string
}

variable "account_ids" {
  description = "List of AWS account IDs to apply security baselines"
  type        = list(string)
}

variable "organization_id" {
  description = "AWS Organization ID"
  type        = string
}
