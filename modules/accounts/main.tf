# ---------------------------------------------------------------------------
# Accounts module — AWS account provisioning
# ---------------------------------------------------------------------------

# Core OU accounts
resource "aws_organizations_account" "logging" {
  name      = "Logging"
  email     = var.logging_account_email
  parent_id = var.core_ou_id

  tags = {
    Name     = "Logging"
    Category = "Core"
  }
}

resource "aws_organizations_account" "security" {
  name      = "Security"
  email     = var.security_account_email
  parent_id = var.core_ou_id

  tags = {
    Name     = "Security"
    Category = "Core"
  }
}

resource "aws_organizations_account" "network" {
  name      = "Network"
  email     = var.network_account_email
  parent_id = var.core_ou_id

  tags = {
    Name     = "Network"
    Category = "Core"
  }
}

# Workload OU accounts
resource "aws_organizations_account" "dev" {
  name      = "Dev"
  email     = var.dev_account_email
  parent_id = var.workload_ou_id

  tags = {
    Name     = "Dev"
    Category = "Workload"
    Tier     = "NonProd"
  }
}

resource "aws_organizations_account" "staging" {
  name      = "Staging"
  email     = var.staging_account_email
  parent_id = var.workload_ou_id

  tags = {
    Name     = "Staging"
    Category = "Workload"
    Tier     = "NonProd"
  }
}

resource "aws_organizations_account" "prod" {
  name      = "Prod"
  email     = var.prod_account_email
  parent_id = var.workload_ou_id

  tags = {
    Name     = "Prod"
    Category = "Workload"
    Tier     = "Prod"
  }
}
