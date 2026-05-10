# ---------------------------------------------------------------------------
# Organization module outputs
# ---------------------------------------------------------------------------

output "organization_id" {
  description = "AWS Organization ID"
  value       = aws_organizations_organization.this.id
}

output "core_ou_id" {
  description = "Core OU ID"
  value       = aws_organizations_organizational_unit.core.id
}

output "workload_ou_id" {
  description = "Workload OU ID"
  value       = aws_organizations_organizational_unit.workload.id
}

output "sandbox_ou_id" {
  description = "Sandbox OU ID"
  value       = aws_organizations_organizational_unit.sandbox.id
}
