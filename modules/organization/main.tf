# ---------------------------------------------------------------------------
# Organization module — AWS Organization, OUs, and SCPs
# ---------------------------------------------------------------------------

resource "aws_organizations_organization" "this" {
  aws_service_access_principals = [
    "cloudtrail.amazonaws.com",
    "config.amazonaws.com",
    "guardduty.amazonaws.com",
    "securityhub.amazonaws.com",
    "macie.amazonaws.com",
    "access-analyzer.amazonaws.com",
    "account.amazonaws.com",
  ]

  feature_set = "ALL"
}

# ---------------------------------------------------------------------------
# Organizational Units
# ---------------------------------------------------------------------------

resource "aws_organizations_organizational_unit" "core" {
  name      = var.core_ou_name
  parent_id = aws_organizations_organization.this.roots[0].id
}

resource "aws_organizations_organizational_unit" "workload" {
  name      = var.workload_ou_name
  parent_id = aws_organizations_organization.this.roots[0].id
}

resource "aws_organizations_organizational_unit" "sandbox" {
  name      = var.sandbox_ou_name
  parent_id = aws_organizations_organization.this.roots[0].id
}

# ---------------------------------------------------------------------------
# Service Control Policies
# ---------------------------------------------------------------------------

# Core OU — prevent leaving the org, prevent IAM wildcards in production paths
resource "aws_organizations_policy" "core_scp" {
  name        = "CoreOU-Guardrails"
  description = "Guardrails for Core OU accounts — prevent org exit, IAM wildcards, and public S3"
  type        = "SERVICE_CONTROL_POLICY"
  content     = file("${path.module}/policies/core_scp.json")
}

resource "aws_organizations_policy_attachment" "core_scp" {
  policy_id = aws_organizations_policy.core_scp.id
  target_id = aws_organizations_organizational_unit.core.id
}

# Workload OU — restrict regions, prevent public resources, enforce encryption
resource "aws_organizations_policy" "workload_scp" {
  name        = "WorkloadOU-Guardrails"
  description = "Guardrails for Workload OU — region restrictions, no public access, encryption required"
  type        = "SERVICE_CONTROL_POLICY"
  content     = templatefile(
    "${path.module}/policies/workload_scp.json.tpl",
    { allowed_regions = jsonencode(var.allowed_regions) }
  )
}

resource "aws_organizations_policy_attachment" "workload_scp" {
  policy_id = aws_organizations_policy.workload_scp.id
  target_id = aws_organizations_organizational_unit.workload.id
}

# Sandbox OU — maximum restrictions: no expensive services, no IAM changes
resource "aws_organizations_policy" "sandbox_scp" {
  name        = "SandboxOU-Restricted"
  description = "Sandbox OU — restricted services, no production-capable IAM, region-locked"
  type        = "SERVICE_CONTROL_POLICY"
  content     = templatefile(
    "${path.module}/policies/sandbox_scp.json.tpl",
    { allowed_regions = jsonencode(var.allowed_regions) }
  )
}

resource "aws_organizations_policy_attachment" "sandbox_scp" {
  policy_id = aws_organizations_policy.sandbox_scp.id
  target_id = aws_organizations_organizational_unit.sandbox.id
}
