# ---------------------------------------------------------------------------
# Logging module — centralized CloudTrail, S3 access logs, Config aggregator
# ---------------------------------------------------------------------------

# Centralized logging bucket
resource "aws_s3_bucket" "central_logs" {
  bucket = "${var.organization_name}-central-logs"

  tags = {
    Name = "${var.organization_name}-central-logs"
  }
}

resource "aws_s3_bucket_versioning" "central_logs" {
  bucket = aws_s3_bucket.central_logs.id
  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "central_logs" {
  bucket = aws_s3_bucket.central_logs.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

resource "aws_s3_bucket_lifecycle_configuration" "central_logs" {
  bucket = aws_s3_bucket.central_logs.id

  rule {
    id     = "transition-to-glacier"
    status = "Enabled"

    transition {
      days          = 90
      storage_class = "STANDARD_IA"
    }

    transition {
      days          = 180
      storage_class = "GLACIER"
    }

    expiration {
      days = var.log_retention_days
    }
  }
}

# Bucket policy — allow CloudTrail and Config from org accounts
resource "aws_s3_bucket_policy" "central_logs" {
  bucket = aws_s3_bucket.central_logs.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "AllowCloudTrailWrite"
        Effect = "Allow"
        Principal = {
          Service = "cloudtrail.amazonaws.com"
        }
        Action   = "s3:PutObject"
        Resource = "${aws_s3_bucket.central_logs.arn}/AWSLogs/*/CloudTrail/*"
        Condition = {
          StringEquals = {
            "aws:SourceOrgID" = var.organization_id
          }
        }
      },
      {
        Sid    = "AllowConfigWrite"
        Effect = "Allow"
        Principal = {
          Service = "config.amazonaws.com"
        }
        Action   = "s3:PutObject"
        Resource = "${aws_s3_bucket.central_logs.arn}/AWSLogs/*/Config/*"
        Condition = {
          StringEquals = {
            "aws:SourceOrgID" = var.organization_id
          }
        }
      },
      {
        Sid    = "AllowSSLRequestsOnly"
        Effect = "Deny"
        Principal = {
          AWS = "*"
        }
        Action   = "s3:*"
        Resource = [
          aws_s3_bucket.central_logs.arn,
          "${aws_s3_bucket.central_logs.arn}/*"
        ]
        Condition = {
          Bool = {
            "aws:SecureTransport" = "false"
          }
        }
      }
    ]
  })
}

# ---------------------------------------------------------------------------
# Organization CloudTrail
# ---------------------------------------------------------------------------

resource "aws_cloudtrail" "org_trail" {
  name                       = "${var.organization_name}-org-trail"
  s3_bucket_name            = aws_s3_bucket.central_logs.id
  is_organization_trail      = true
  is_multi_region_trail      = true
  enable_log_file_validation = true
  kms_key_id                 = null  # Add KMS key ARN for SSE-KMS

  cloud_watch_logs_group_arn = null  # Add CloudWatch Logs group ARN if desired

  event_selector {
    read_write_type           = "All"
    include_management_events = true

    data_resource {
      type   = "AWS::S3::Object"
      values = ["arn:aws:s3:::"]
    }

    data_resource {
      type   = "AWS::Lambda::Function"
      values = ["arn:aws:lambda:"]
    }
  }

  tags = {
    Name = "${var.organization_name}-org-trail"
  }

  depends_on = [aws_s3_bucket_policy.central_logs]
}

# ---------------------------------------------------------------------------
# AWS Config Organization Aggregator
# ---------------------------------------------------------------------------

resource "aws_config_configuration_aggregator" "org" {
  name = "${var.organization_name}-config-aggregator"

  account_aggregation_source {
    account_ids = ["*"]
    regions     = ["*"]
    all_regions = true
  }

  depends_on = [aws_cloudtrail.org_trail]
}
