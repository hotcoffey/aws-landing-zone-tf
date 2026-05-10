# ---------------------------------------------------------------------------
# Organization module variables
# ---------------------------------------------------------------------------

variable "organization_name" {
  description = "Name of the AWS Organization"
  type        = string
}

variable "primary_region" {
  description = "Primary AWS region"
  type        = string
}

variable "allowed_regions" {
  description = "List of AWS regions allowed by SCPs"
  type        = list(string)
}

variable "core_ou_name" {
  description = "Name of the Core OU"
  type        = string
  default     = "Core"
}

variable "workload_ou_name" {
  description = "Name of the Workload OU"
  type        = string
  default     = "Workload"
}

variable "sandbox_ou_name" {
  description = "Name of the Sandbox OU"
  type        = string
  default     = "Sandbox"
}
