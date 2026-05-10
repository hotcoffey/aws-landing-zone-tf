# ---------------------------------------------------------------------------
# Root outputs
# ---------------------------------------------------------------------------

output "organization_id" {
  description = "AWS Organization ID"
  value       = module.organization.organization_id
}

output "core_ou_id" {
  description = "Core OU ID"
  value       = module.organization.core_ou_id
}

output "workload_ou_id" {
  description = "Workload OU ID"
  value       = module.organization.workload_ou_id
}

output "sandbox_ou_id" {
  description = "Sandbox OU ID"
  value       = module.organization.sandbox_ou_id
}

output "logging_account_id" {
  description = "Logging account ID"
  value       = module.accounts.logging_account_id
}

output "security_account_id" {
  description = "Security account ID"
  value       = module.accounts.security_account_id
}

output "network_account_id" {
  description = "Network account ID"
  value       = module.accounts.network_account_id
}

output "dev_account_id" {
  description = "Dev account ID"
  value       = module.accounts.dev_account_id
}

output "staging_account_id" {
  description = "Staging account ID"
  value       = module.accounts.staging_account_id
}

output "prod_account_id" {
  description = "Prod account ID"
  value       = module.accounts.prod_account_id
}

output "central_log_bucket_arn" {
  description = "ARN of the centralized logging S3 bucket"
  value       = module.logging.central_log_bucket_arn
}
