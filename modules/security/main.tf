# ---------------------------------------------------------------------------
# Security module — IAM password policy, Config, GuardDuty, Block Public Access
# ---------------------------------------------------------------------------

# IAM Account Password Policy
resource "aws_iam_account_password_policy" "this" {
  minimum_password_length        = 14
  require_lowercase_characters   = true
  require_uppercase_characters   = true
  require_numbers                = true
  require_symbols                = true
  allow_users_to_change_password = true
  max_password_age               = 90
  password_reuse_prevention      = 24
}

# S3 Block Public Access — org-wide
resource "aws_s3_account_public_access_block" "this" {
  count = length(var.account_ids)

  account_id              = var.account_ids[count.index]
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

# Default EBS Encryption
resource "aws_ebs_encryption_by_default" "this" {
  enabled = true
}

# ---------------------------------------------------------------------------
# AWS Config — organization-level conformance pack
# ---------------------------------------------------------------------------

resource "aws_config_conformance_pack" "cis_benchmark" {
  name = "CIS-AWS-Foundations-Benchmark"

  template_body = <<-EOT
    Resources:
      IAMMFAEnabled:
        Type: "AWS::Config::ConfigRule"
        Properties:
          ConfigRuleName: "iam-mfa-enabled"
          Source:
            Owner: "AWS"
            SourceIdentifier: "IAM_MFA_ENABLED_FOR_ALL_CONSOLE_USERS"

      RootAccountMFAEnabled:
        Type: "AWS::Config::ConfigRule"
        Properties:
          ConfigRuleName: "root-account-mfa-enabled"
          Source:
            Owner: "AWS"
            SourceIdentifier: "ROOT_ACCOUNT_MFA_ENABLED"

      RootAccountHardwareMFA:
        Type: "AWS::Config::ConfigRule"
        Properties:
          ConfigRuleName: "root-account-hardware-mfa-enabled"
          Source:
            Owner: "AWS"
            SourceIdentifier: "ROOT_ACCOUNT_HARDWARE_MFA_ENABLED"
  EOT

  depends_on = [aws_iam_account_password_policy.this]
}

# ---------------------------------------------------------------------------
# GuardDuty — delegated admin in security account
# ---------------------------------------------------------------------------

resource "aws_guardduty_detector" "this" {
  enable = true

  datasources {
    s3_logs {
      enable = true
    }
    kubernetes {
      audit_logs {
        enable = true
      }
    }
    malware_protection {
      scan_ec2_instance_with_findings {
        ebs_volumes {
          enable = true
        }
      }
    }
  }

  finding_publishing_frequency = "FIFTEEN_MINUTES"

  tags = {
    Name = "${var.organization_name}-guardduty"
  }
}
