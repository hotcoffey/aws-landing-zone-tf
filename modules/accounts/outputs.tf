# ---------------------------------------------------------------------------
# Accounts module outputs
# ---------------------------------------------------------------------------

output "logging_account_id" {
  description = "Logging account ID"
  value       = aws_organizations_account.logging.id
}

output "security_account_id" {
  description = "Security account ID"
  value       = aws_organizations_account.security.id
}

output "network_account_id" {
  description = "Network account ID"
  value       = aws_organizations_account.network.id
}

output "dev_account_id" {
  description = "Dev account ID"
  value       = aws_organizations_account.dev.id
}

output "staging_account_id" {
  description = "Staging account ID"
  value       = aws_organizations_account.staging.id
}

output "prod_account_id" {
  description = "Prod account ID"
  value       = aws_organizations_account.prod.id
}
