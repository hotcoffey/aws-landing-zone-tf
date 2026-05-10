# ---------------------------------------------------------------------------
# Root module — orchestrates all landing zone components
# ---------------------------------------------------------------------------

terraform {
  required_version = ">= 1.5"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }

  backend "s3" {
    bucket         = "hotcoffey-tf-state"
    key            = "landing-zone/terraform.tfstate"
    region         = "us-east-1"
    dynamodb_table = "hotcoffey-tf-locks"
    encrypt        = true
  }
}

provider "aws" {
  region = var.primary_region

  default_tags {
    tags = {
      ManagedBy = "Terraform"
      Repo      = "aws-landing-zone-tf"
      Owner     = "Josh Coffey"
    }
  }
}

# Provider for us-east-1 (required for ACM and certain org-level resources)
provider "aws" {
  alias  = "us_east_1"
  region = "us-east-1"

  default_tags {
    tags = {
      ManagedBy = "Terraform"
      Repo      = "aws-landing-zone-tf"
      Owner     = "Josh Coffey"
    }
  }
}

# ---------------------------------------------------------------------------
# Organization + OUs + SCPs
# ---------------------------------------------------------------------------

module "organization" {
  source = "./modules/organization"

  organization_name    = var.organization_name
  primary_region       = var.primary_region
  allowed_regions      = var.allowed_regions
  core_ou_name         = var.core_ou_name
  workload_ou_name     = var.workload_ou_name
  sandbox_ou_name      = var.sandbox_ou_name
}

# ---------------------------------------------------------------------------
# Accounts
# ---------------------------------------------------------------------------

module "accounts" {
  source = "./modules/accounts"

  depends_on = [module.organization]

  organization_id        = module.organization.organization_id
  core_ou_id             = module.organization.core_ou_id
  workload_ou_id         = module.organization.workload_ou_id
  sandbox_ou_id          = module.organization.sandbox_ou_id
  primary_region         = var.primary_region

  logging_account_email  = var.logging_account_email
  security_account_email = var.security_account_email
  network_account_email  = var.network_account_email
  dev_account_email      = var.dev_account_email
  staging_account_email  = var.staging_account_email
  prod_account_email     = var.prod_account_email
}

# ---------------------------------------------------------------------------
# Networking (per workload account)
# ---------------------------------------------------------------------------

module "networking" {
  source = "./modules/networking"

  providers = {
    aws         = aws
    aws.us_east = aws.us_east_1
  }

  depends_on = [module.accounts]

  primary_region       = var.primary_region
  vpc_cidr             = var.vpc_cidr
  transit_gateway_id   = var.transit_gateway_id
  logging_bucket_arn   = module.logging.central_log_bucket_arn

  dev_account_id       = module.accounts.dev_account_id
  staging_account_id   = module.accounts.staging_account_id
  prod_account_id      = module.accounts.prod_account_id
  network_account_id   = module.accounts.network_account_id
}

# ---------------------------------------------------------------------------
# Security baseline (all accounts)
# ---------------------------------------------------------------------------

module "security" {
  source = "./modules/security"

  depends_on = [module.accounts, module.organization]

  organization_id       = module.organization.organization_id
  primary_region        = var.primary_region
  logging_bucket_arn    = module.logging.central_log_bucket_arn

  account_ids = [
    module.accounts.logging_account_id,
    module.accounts.security_account_id,
    module.accounts.network_account_id,
    module.accounts.dev_account_id,
    module.accounts.staging_account_id,
    module.accounts.prod_account_id,
  ]
}

# ---------------------------------------------------------------------------
# Centralized logging
# ---------------------------------------------------------------------------

module "logging" {
  source = "./modules/logging"

  depends_on = [module.accounts]

  primary_region        = var.primary_region
  logging_account_id    = module.accounts.logging_account_id
  organization_id       = module.organization.organization_id
  log_retention_days    = var.log_retention_days
}
